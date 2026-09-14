import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/news_service.dart';
import 'package:lagoskonnect/models/news.dart';
import 'package:lagoskonnect/widgets/common/news_card.dart';
import 'package:lagoskonnect/pages/app/news_detail_page.dart';
import 'package:lagoskonnect/widgets/common/app_page_scaffold.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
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

  Future<void> _fetchNews() async {
    if (!_hasMore || _isLoading) return;

    setState(() => _isLoading = true);

    final newsService = Provider.of<NewsService>(context, listen: false);
    final response = await newsService.fetchNews(page: _currentPage);

    if (response.isSuccess && response.data != null) {
      final result = response.data!;
      setState(() {
        _news.addAll(result.data);
        _hasMore = result.hasMore;
        _currentPage++;
      });
    } else {
      setState(() =>
          _errorMessage = response.error?.message ?? 'Failed to load news');
    }

    setState(() => _isLoading = false);
  }

  Future<void> _refresh() async {
    setState(() {
      _news = [];
      _currentPage = 1;
      _hasMore = true;
      _errorMessage = null;
    });
    await _fetchNews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('News'),
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: _errorMessage != null
          ? _buildError()
          : _news.isEmpty
              ? _buildLoading()
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollEndNotification &&
                          notification.metrics.extentAfter < 100) {
                        _fetchNews();
                      }
                      return false;
                    },
                    child: ListView.builder(
                      itemCount: _news.length + (_hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _news.length) {
                          _fetchNews();
                          return const Padding(
                            padding: EdgeInsets.all(AppDimensions.paddingM),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final news = _news[index];
                        return NewsCard(
                          news: news,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AppPageScaffold(
                                page: NewsDetailPage(news: news),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
    );
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Something went wrong',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _refresh,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
