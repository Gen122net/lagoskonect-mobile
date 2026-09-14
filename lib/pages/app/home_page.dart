import 'package:flutter/material.dart';
import 'package:lagoskonnect/pages/app/create_post_page.dart';
import 'package:lagoskonnect/pages/app/referral_page.dart';
import 'package:lagoskonnect/pages/app/chat_list_page.dart';
import 'package:lagoskonnect/pages/app/news_page.dart';
import 'package:lagoskonnect/pages/app/news_detail_page.dart';
import 'package:lagoskonnect/pages/main_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/news_service.dart';
import 'package:lagoskonnect/services/reel_service.dart';
import 'package:lagoskonnect/models/news.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/widgets/common/app_drawer.dart'; // Added Drawer Import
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
  List<Reel> _reels = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final newsService = context.read<NewsService>();
    final reelService = context.read<ReelService>();

    final newsRes = await newsService.fetchNews(page: 1);
    final reelRes = await reelService.fetchReels(page: 1);

    if (!mounted) return;
    setState(() {
      if (newsRes.isSuccess && newsRes.data != null) {
        _recentNews = newsRes.data!.data.take(5).toList();
      }
      if (reelRes.isSuccess && reelRes.data != null) {
        _reels = reelRes.data!.data.take(10).toList();
      }
      _loading = false;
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
      drawer: const AppDrawer(currentRoute: '/home'), // Added Drawer
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Header ──
              SliverToBoxAdapter(child: _buildHeader(firstName, lga, dateStr)),

              // ── Promo banner ──
              SliverToBoxAdapter(child: _buildBanner()),

              // ── Quick Actions ──
              SliverToBoxAdapter(child: _buildQuickActions()),

              // ── Reels row ──
              SliverToBoxAdapter(child: _buildReelsSection()),

              // ── Recent News ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingL,
                    AppDimensions.paddingM,
                    AppDimensions.paddingL,
                    AppDimensions.paddingS,
                  ),
                  child:
                      Text('Recent News', style: AppTextStyles.headlineSmall),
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
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textMuted),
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
          // BuildContext must be extracted to open Scaffold drawer
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () => Scaffold.of(ctx).openDrawer(), // Opens the drawer
              child: AvatarWidget(
                size: 44,
                fallbackText: firstName,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Home',
                      style: AppTextStyles.labelMedium
                          .copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${_greeting()}, $firstName!',
                  style: AppTextStyles.titleLarge
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '$lga, $dateStr',
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary),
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
              onPressed: () =>
                  Navigator.of(context).pushNamed('/notifications'),
              icon: const Icon(Icons.notifications_none_rounded, size: 22),
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingL,
        vertical: AppDimensions.paddingS,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        child: AspectRatio(
          aspectRatio: 16 / 7,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryDark, // Fallback color
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Replace with your NetworkImage from advert API
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryDark.withValues(alpha: 0.8),
                        AppColors.primary.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
                // Text Content matching Figma
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'His Excellency\nBabajide Sanwo-Olu',
                        style: AppTextStyles.labelSmall
                            .copyWith(color: AppColors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Commits to Empower\nLagos Youths\non ICT Training',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Carousel dots
                Positioned(
                  bottom: 8,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDot(true),
                      _buildDot(false),
                      _buildDot(false),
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

  Widget _buildDot(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: isActive ? 16 : 6,
      height: 6,
      decoration: BoxDecoration(
        color:
            isActive ? AppColors.white : AppColors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  // ... _buildQuickActions, _buildReelsSection, etc. remain exactly the same as previously written
  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(
        icon: Icons.article_outlined,
        tint: const Color(0xFFE8F5E9),
        iconColor: AppColors.primary,
        title: 'Read local news',
        subtitle: "What's happening near you",
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AppPageScaffold(page: NewsPage()),
          ),
        ),
      ),
      _QuickAction(
        icon: Icons.card_giftcard_outlined,
        tint: const Color(0xFFFFF3E0),
        iconColor: AppColors.warning,
        title: 'Earn ₦250 per referral',
        subtitle: 'Invite friends to LagosKonect',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AppPageScaffold(page: ReferralPage()),
          ),
        ),
      ),
      _QuickAction(
        icon: Icons.forum_outlined,
        tint: const Color(0xFFE3F2FD),
        iconColor: AppColors.info,
        title: 'Join community chat',
        subtitle: 'Talk with your neighbours',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AppPageScaffold(page: ChatListPage()),
          ),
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
          ...actions.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: a,
              )),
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
                  MaterialPageRoute(
                    builder: (_) => const MainPage(initialIndex: 1),
                  ),
                ),
                child: Text(
                  'See All >',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.primary),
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
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingL),
                  itemCount: _reels.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final r = _reels[i];
                    return ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.borderRadiusMD),
                      child: Container(
                        width: 100,
                        color: AppColors.darkSurface,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (r.thumbnailUrl != null &&
                                r.thumbnailUrl!.isNotEmpty)
                              Image.network(r.thumbnailUrl!, fit: BoxFit.cover)
                            else
                              Container(color: AppColors.darkSurface),
                            const Center(
                              child: Icon(Icons.play_circle_fill,
                                  color: Colors.white70, size: 36),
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
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.titleSmall),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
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
              builder: (_) => AppPageScaffold(
                page: NewsDetailPage(news: news),
              ),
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
                          'PROPOSAL',
                          style: AppTextStyles.overline
                              .copyWith(color: AppColors.primary),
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
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textMuted),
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
