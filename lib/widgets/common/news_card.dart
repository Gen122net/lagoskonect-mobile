import 'package:flutter/material.dart';
import 'package:lagoskonnect/models/news.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class NewsCard extends StatelessWidget {
  final News news;
  final VoidCallback? onTap;

  const NewsCard({super.key, required this.news, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: AppDimensions.paddingS,
      ),
      color: AppColors.bg,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            if (news.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
                child: Text(
                  news.title,
                  style: AppTextStyles.headlineSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (news.summary.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingM,
                  vertical: AppDimensions.paddingSM,
                ),
                child: Text(
                  news.summary,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            _buildMedia(),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      child: Row(
        children: [
          AvatarWidget(
            size: AppDimensions.avatarSM,
            fallbackText: news.authorName ?? news.sourceName ?? 'Lagos Konnect',
          ),
          const SizedBox(width: AppDimensions.paddingSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  news.authorName ?? news.sourceName ?? 'Lagos Konnect',
                  style: AppTextStyles.titleMedium,
                  maxLines: 1,
                ),
                Text(
                  news.lgaName ?? 'Lagos State',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          if (news.breaking)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusSM),
              ),
              child: Text(
                'BREAKING',
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMedia() {
    if (news.imageUrl == null || news.imageUrl!.isEmpty) {
      return const SizedBox.shrink();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(news.imageUrl!),
            fit: BoxFit.cover,
          ),
          color: AppColors.surfaceHover,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: AppDimensions.paddingSM,
      ),
      child: Row(
        children: [
          _buildAction(Icons.favorite_border, '${news.likes}', AppColors.error),
          const SizedBox(width: AppDimensions.paddingSM),
          _buildAction(Icons.comment_outlined, '${news.comments}', AppColors.info),
          const SizedBox(width: AppDimensions.paddingSM),
          _buildAction(Icons.share_outlined, '${news.shares}', AppColors.textSecondary),
          const Spacer(),
          Text(
            '${news.views} views',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: AppDimensions.iconSM, color: color),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: color)),
      ],
    );
  }
}
