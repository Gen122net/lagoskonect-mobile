import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.bg,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black38,
                  child: IconButton(
                    icon: const Icon(Icons.favorite_border, color: Colors.white, size: 20),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.surfaceHover,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Icon(Icons.image_outlined, size: 80, color: AppColors.textMuted), // Placeholder hero image
                    // Gradient to ensure back button is readable
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black54, Colors.transparent, Colors.transparent],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              transform: Matrix4.translationValues(0, -20, 0), // Pulls the container up over the image
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 6),
                        Text('Thur, 19, Aug • 12:00PM', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Everlasting Worship Night 2026', style: AppTextStyles.displaySmall.copyWith(fontSize: 22)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        // Face pile
                        SizedBox(
                          width: 40,
                          child: Stack(
                            children: const [
                              CircleAvatar(radius: 12, backgroundColor: Colors.blue),
                              Positioned(left: 14, child: CircleAvatar(radius: 12, backgroundColor: Colors.red)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('50k people are going', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                        const Spacer(),
                        Text('Visit website →', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                      ],
                    ),
                    const SizedBox(height: 32),

                    Text('About', style: AppTextStyles.titleLarge),
                    const SizedBox(height: 12),
                    Text(
                      'Everlasting worship Night is a yearly program where youths and oldies come together to celebrate and be happy in the presence of the lord...',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: Text('Read More', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                    ),

                    const SizedBox(height: 32),

                    // Map Placeholder
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        color: AppColors.surfaceHover,
                        child: const Center(
                          child: Icon(Icons.map_outlined, size: 40, color: AppColors.textMuted),
                        ),
                      ),
                    ),

                    const SizedBox(height: 100), // Bottom padding for floating button
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      // Floating Action Button matching Figma
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Get Ticket', style: AppTextStyles.labelLarge.copyWith(color: Colors.white)),
                Text('\$ Free', style: AppTextStyles.labelLarge.copyWith(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}