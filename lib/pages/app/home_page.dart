import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lagoskonnect/pages/app/create_post_page.dart';
import 'package:lagoskonnect/pages/app/referral_page.dart';
import 'package:lagoskonnect/pages/app/chat_list_page.dart';
import 'package:lagoskonnect/pages/app/marketplace_page.dart';
import 'package:lagoskonnect/pages/app/news_page.dart';
import 'package:lagoskonnect/pages/app/news_detail_page.dart';
import 'package:lagoskonnect/pages/main_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/news_service.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/services/referral_service.dart';
import 'package:lagoskonnect/services/challenge_service.dart';
import 'package:lagoskonnect/services/api_client.dart';
import 'package:lagoskonnect/models/news.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/models/referral.dart';
import 'package:lagoskonnect/models/challenge.dart';
import 'package:lagoskonnect/pages/app/challenge_page.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/widgets/common/app_drawer.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<News> _recentNews = [];
  List<News> _headlineNews = [];
  List<Reel> _reels = [];
  Challenge? _challenge;
  int? _rewardRate;
  bool _loading = true;

  final _bannerController = PageController();
  int _bannerIndex = 0;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final newsService = context.read<NewsService>();
    final reelService = context.read<ReelService>();
    final challengeService = context.read<ChallengeService>();
    final referralService = context.read<ReferralService>();

    final results = await Future.wait([
      newsService.fetchNews(page: 1, perPage: 10),
      reelService.fetchReels(page: 1),
      challengeService.fetchCurrent(),
      referralService.fetchSummary(),
    ]);

    if (!mounted) return;

    final newsRes = results[0] as ApiResponse<PaginatedResult<News>>;
    final reelRes = results[1] as ApiResponse<PaginatedResult<Reel>>;
    final challengeRes = results[2] as ApiResponse<Challenge>;
    final referralRes = results[3] as ApiResponse<ReferralSummary>;

    setState(() {
      if (newsRes.isSuccess && newsRes.data != null) {
        final all = newsRes.data!.data;
        final headlines = all.where((n) => n.isHeadline).toList();
        // Fall back to the freshest items so the banner is never empty just
        // because nothing has been flagged as a headline yet.
        _headlineNews = headlines.isNotEmpty ? headlines.take(5).toList() : all.take(3).toList();
        _recentNews = all.take(6).toList();
      }
      if (reelRes.isSuccess && reelRes.data != null) {
        _reels = reelRes.data!.data.take(10).toList();
      }
      if (challengeRes.isSuccess) {
        _challenge = challengeRes.data;
      }
      if (referralRes.isSuccess && referralRes.data != null) {
        _rewardRate = referralRes.data!.rewardRate;
      }
      _loading = false;
    });

    _startBannerAutoplay();
  }

  void _startBannerAutoplay() {
    _bannerTimer?.cancel();
    if (_headlineNews.length < 2) return;
    _bannerTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % _headlineNews.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final firstName = (user?.displayName ?? 'there').split(' ').first;
    final lga = user?.lgaName ?? 'your area';
    final dateStr = DateFormat('EEEE, d MMMM y').format(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.bg,
      drawer: const AppDrawer(currentRoute: '/home'),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(firstName, lga, dateStr)),
              SliverToBoxAdapter(child: _buildBanner()),
              SliverToBoxAdapter(child: _buildQuickActions()),
              if (_challenge != null) SliverToBoxAdapter(child: _buildChallengeBanner(_challenge!)),
              SliverToBoxAdapter(child: _buildReelsSection()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingL,
                    AppDimensions.paddingM,
                    AppDimensions.paddingL,
                    AppDimensions.paddingS,
                  ),
                  child: Text('Recent News', style: AppTextStyles.headlineSmall),
                ),
              ),
              if (_loading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (_recentNews.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.paddingL),
                    child: Text(
                      'No news yet',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _NewsTile(news: _recentNews[i]),
                    childCount: _recentNews.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 88)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreatePostPage()),
          );
        },
        backgroundColor: AppColors.primary,
        elevation: 2,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }

  Widget _buildHeader(String firstName, String lga, String dateStr) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingL,
        AppDimensions.paddingM,
        AppDimensions.paddingM,
        AppDimensions.paddingS,
      ),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () => Scaffold.of(ctx).openDrawer(),
              child: AvatarWidget(size: 44, fallbackText: firstName),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Home', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                const SizedBox(height: 2),
                Text(
                  '${_greeting()}, $firstName!',
                  style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '$lga, $dateStr',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: IconButton(
              onPressed: () => Navigator.of(context).pushNamed('/notifications'),
              icon: const Icon(Icons.notifications_none_rounded, size: 22),
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    if (_loading && _headlineNews.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingL,
          vertical: AppDimensions.paddingS,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(color: AppColors.surfaceHover),
          ),
        ),
      );
    }
    if (_headlineNews.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingL,
        vertical: AppDimensions.paddingS,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _bannerController,
                itemCount: _headlineNews.length,
                onPageChanged: (i) => setState(() => _bannerIndex = i),
                itemBuilder: (context, i) => _bannerSlide(_headlineNews[i]),
              ),
              if (_headlineNews.length > 1)
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _headlineNews.length,
                      (i) => _buildDot(i == _bannerIndex),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bannerSlide(News news) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AppPageScaffold(page: NewsDetailPage(news: news)),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
            Image.network(
              news.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.primaryDark),
            )
          else
            Container(color: AppColors.primaryDark),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withValues(alpha: 0.65), Colors.transparent],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),
          Positioned(
            left: 16, right: 16, bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (news.authorName != null && news.authorName!.isNotEmpty)
                  Text(
                    news.authorName!,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.white70),
                  ),
                const SizedBox(height: 4),
                Text(
                  news.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(color: AppColors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Read story', style: AppTextStyles.labelMedium.copyWith(color: AppColors.white)),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_rounded, color: AppColors.white, size: 16),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: isActive ? 16 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? AppColors.white : AppColors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildChallengeBanner(Challenge challenge) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingL,
        AppDimensions.paddingS,
        AppDimensions.paddingL,
        AppDimensions.paddingS,
      ),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AppPageScaffold(page: ChallengePage())),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          child: Image.network(
            'https://lagoskonect.com/assets/lagos/challenge-plate.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => AspectRatio(
              aspectRatio: 16 / 7,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                alignment: Alignment.centerLeft,
                child: Text(
                  '₦50K Weekly Skill Challenge — ${challenge.title}',
                  style: AppTextStyles.titleMedium.copyWith(color: AppColors.white, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    final rewardCopy = _rewardRate != null ? 'Earn ₦$_rewardRate per referral' : 'Earn rewards for referrals';

    final actions = [
      _QuickAction(
        icon: Icons.article_outlined,
        tint: const Color(0xFFE8F5E9),
        iconColor: AppColors.primary,
        title: 'Local News',
        subtitle: "What's happening near you",
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AppPageScaffold(page: NewsPage())),
        ),
      ),
      _QuickAction(
        icon: Icons.card_giftcard_outlined,
        tint: const Color(0xFFFFF3E0),
        iconColor: AppColors.warning,
        title: rewardCopy,
        subtitle: 'Invite friends to LagosKonect',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AppPageScaffold(page: ReferralPage())),
        ),
      ),
      _QuickAction(
        icon: Icons.forum_outlined,
        tint: const Color(0xFFE3F2FD),
        iconColor: AppColors.info,
        title: 'Community Chat',
        subtitle: 'Talk with your neighbours',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AppPageScaffold(page: ChatListPage())),
        ),
      ),
      _QuickAction(
        icon: Icons.storefront_outlined,
        tint: const Color(0xFFF3E8FF),
        iconColor: const Color(0xFF7C3AED),
        title: 'Marketplace',
        subtitle: 'Buy & sell your products',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AppPageScaffold(page: MarketplacePage())),
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingL,
        AppDimensions.paddingM,
        AppDimensions.paddingL,
        AppDimensions.paddingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Stay connected to your community',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.35,
            children: actions,
          ),
        ],
      ),
    );
  }

  Widget _buildReelsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.paddingL,
            AppDimensions.paddingM,
            AppDimensions.paddingL,
            AppDimensions.paddingS,
          ),
          child: Row(
            children: [
              Text('Reels', style: AppTextStyles.headlineSmall),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 1)),
                ),
                child: Text(
                  'Watch all',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 140,
          child: _reels.isEmpty
              ? Center(
                  child: Text(
                    'No reels yet',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                  itemCount: _reels.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final r = _reels[i];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                      child: Container(
                        width: 100,
                        color: AppColors.darkSurface,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (r.thumbnailUrl != null && r.thumbnailUrl!.isNotEmpty)
                              Image.network(r.thumbnailUrl!, fit: BoxFit.cover)
                            else
                              Container(color: AppColors.darkSurface),
                            const Center(
                              child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 36),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const Spacer(),
              Text(
                title,
                style: AppTextStyles.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewsTile extends StatelessWidget {
  final News news;
  const _NewsTile({required this.news});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingL,
        vertical: 6,
      ),
      child: Material(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AppPageScaffold(page: NewsDetailPage(news: news)),
            ),
          ),
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: news.imageUrl != null && news.imageUrl!.isNotEmpty
                        ? Image.network(news.imageUrl!, fit: BoxFit.cover)
                        : Container(color: AppColors.surfaceHover),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (news.breaking)
                        Text(
                          'BREAKING',
                          style: AppTextStyles.overline.copyWith(color: AppColors.primary),
                        ),
                      Text(
                        news.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        news.summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
