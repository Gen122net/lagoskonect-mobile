import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lagoskonnect/models/news.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class NewsDetailPage extends StatelessWidget {
  final News news;

  const NewsDetailPage({super.key, required this.news});

  String _publishedLabel() {
    final published = DateTime.tryParse(news.publishedAt);
    if (published == null) return 'Recently published';
    return 'Published ${DateFormat('d MMM y').format(published.toLocal())}';
  }

  String _readingTimeLabel() {
    final content = '${news.summary} ${news.body ?? ''}'.trim();
    final wordCount =
        content.isEmpty ? 1 : content.split(RegExp(r'\s+')).length;
    final minutes = (wordCount / 200).ceil().clamp(1, 99);
    return '$minutes min read';
  }

  @override
  Widget build(BuildContext context) {
    final body = news.body?.trim() ?? '';

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: Text('News and Update', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.borderLight),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                news.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: AppColors.surfaceHover),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary15,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.borderRadiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.campaign_outlined,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        news.breaking
                            ? 'BREAKING NEWS'
                            : news.category.toUpperCase(),
                        style: AppTextStyles.overline.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  news.title,
                  style: AppTextStyles.displaySmall.copyWith(
                    fontSize: 22,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  news.authorName ?? news.sourceName ?? 'Press Office',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _publishedLabel(),
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: CircleAvatar(
                          radius: 2, backgroundColor: AppColors.textMuted),
                    ),
                    Text(
                      _readingTimeLabel(),
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (news.summary.isNotEmpty)
                  Text(
                    news.summary,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textPrimary,
                      height: 1.7,
                    ),
                  ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    body,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.7,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                Row(
                  children: [
                    _EngagementChip(
                        icon: Icons.favorite_border, label: '${news.likes}'),
                    const SizedBox(width: 8),
                    _EngagementChip(
                        icon: Icons.chat_bubble_outline,
                        label: '${news.comments}'),
                    const SizedBox(width: 8),
                    _EngagementChip(
                        icon: Icons.share_outlined, label: '${news.shares}'),
                    const Spacer(),
                    Text(
                      '${news.views} views',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EngagementChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _EngagementChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
