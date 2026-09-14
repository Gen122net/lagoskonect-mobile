import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/models/job.dart';

class JobDetailPage extends StatelessWidget {
  final Job job;

  const JobDetailPage({super.key, required this.job});

  String _publishedLabel() {
    final published = DateTime.tryParse(job.publishedAt);
    if (published == null) return 'Recently posted';
    return DateFormat('d MMM y').format(published.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final description = job.body?.trim().isNotEmpty == true
        ? job.body!.trim()
        : job.excerpt?.trim().isNotEmpty == true
            ? job.excerpt!.trim()
            : 'No job description is available yet.';

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('Job Details', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            decoration: BoxDecoration(
              color: AppColors.primary15,
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.borderRadiusMD),
                  ),
                  child: const Icon(Icons.work_outline_rounded,
                      color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.title, style: AppTextStyles.titleLarge),
                      const SizedBox(height: 4),
                      Text(job.company,
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(Icons.location_on_outlined, job.location ?? 'Lagos'),
              _InfoChip(Icons.schedule_rounded, job.jobType ?? 'Job'),
              _InfoChip(Icons.calendar_today_outlined, _publishedLabel()),
            ],
          ),
          const SizedBox(height: 24),
          Text('Description', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 10),
          Text(
            description,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary, height: 1.7),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(job.sourceUrl == null || job.sourceUrl!.isEmpty
                      ? 'Application details are not available yet.'
                      : 'Apply through ${job.sourceName ?? 'the employer website'}.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              minimumSize: const Size.fromHeight(AppDimensions.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(AppDimensions.borderRadiusBtn),
              ),
            ),
            child: const Text('Apply Now'),
          ),
          const SizedBox(height: 12),
          Text(
            '${job.views} views',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 5),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
