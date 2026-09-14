import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/pages/app/news_detail_page.dart';
import 'package:lagoskonnect/models/news.dart';
import 'package:lagoskonnect/services/news_service.dart';
import 'package:lagoskonnect/widgets/common/app_drawer.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';

class TrendingNewsPage extends StatefulWidget {
  const TrendingNewsPage({super.key});

  @override
  State<TrendingNewsPage> createState() => _TrendingNewsPageState();
}

class _TrendingNewsPageState extends State<TrendingNewsPage> {
  final TextEditingController _searchController = TextEditingController();

  List<News> _news = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchNews({bool refresh = false}) async {
    if (_isLoading && !refresh) return;
    if (!refresh && !_hasMore) return;

    setState(() => _isLoading = true);

    final newsService = context.read<NewsService>();
    final page = refresh ? 1 : _currentPage;
    final response = await newsService.fetchNews(
      page: page,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      final result = response.data!;
      setState(() {
        _news = refresh ? result.data : [..._news, ...result.data];
        _hasMore = result.hasMore;
        _currentPage = page + 1;
        _errorMessage = null;
      });
    } else {
      setState(() =>
          _errorMessage = response.error?.message ?? 'Failed to load news');
    }

    setState(() => _isLoading = false);
  }

  Future<void> _refresh() async {
    _hasMore = true;
    await _fetchNews(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      // As the tab root there's nothing to pop to, so Flutter shows a
      // drawer button here automatically instead of a back arrow.
      drawer: const AppDrawer(currentRoute: '/trending'),
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: Text('Trending News', style: AppTextStyles.headlineMedium),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Premium Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingL, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.borderRadiusLG),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _refresh(),
                  decoration: InputDecoration(
                    hintText: 'Search.....',
                    hintStyle: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.textMuted),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppDimensions.paddingL, 16, AppDimensions.paddingL, 8),
              child: Text('Latest News', style: AppTextStyles.headlineSmall),
            ),

            // News List
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null && _news.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 40, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(_errorMessage!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextButton(onPressed: _refresh, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_news.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_news.isEmpty) {
      return Center(
        child: Text('No news yet',
            style:
                AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.primary,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollEndNotification &&
              notification.metrics.extentAfter < 200) {
            _fetchNews();
          }
          return false;
        },
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingL, vertical: 8),
          itemCount: _news.length + (_hasMore ? 1 : 0),
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            if (index == _news.length) {
              return const Padding(
                padding: EdgeInsets.all(AppDimensions.paddingM),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final item = _news[index];
            return _TrendingNewsCard(
              tag: item.category,
              title: item.title,
              time: _formatTime(item.publishedAt.isNotEmpty
                  ? item.publishedAt
                  : item.createdAt),
              category: item.category,
              imageUrl: item.imageUrl,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AppPageScaffold(
                      page: NewsDetailPage(news: item),
                      currentIndex: 3,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _formatTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 2) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('d MMM y').format(dt.toLocal());
  }
}

class _TrendingNewsCard extends StatelessWidget {
  final String tag;
  final String title;
  final String time;
  final String category;
  final String? imageUrl;
  final VoidCallback onTap;

  const _TrendingNewsCard({
    required this.tag,
    required this.title,
    required this.time,
    required this.category,
    required this.onTap,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Left
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 80,
                    height: 80,
                    color: AppColors.surfaceHover,
                    child: imageUrl != null && imageUrl!.isNotEmpty
                        ? Image.network(
                            imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_outlined,
                                color: AppColors.textMuted),
                          )
                        : const Icon(Icons.image_outlined,
                            color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(width: 14),

                // Content Right
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tag.toUpperCase(),
                        style: AppTextStyles.overline.copyWith(
                            color: AppColors.primary, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall.copyWith(height: 1.4),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            time,
                            style: AppTextStyles.caption.copyWith(
                                color: AppColors.textMuted, fontSize: 11),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: CircleAvatar(
                                radius: 2,
                                backgroundColor: AppColors.textMuted),
                          ),
                          Text(
                            category,
                            style: AppTextStyles.caption.copyWith(
                                color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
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
