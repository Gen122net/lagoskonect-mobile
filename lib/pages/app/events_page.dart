import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/pages/app/event_detail_page.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  int _categoryIndex = 0;
  final _categories = ['All', '💼 Business', '⚽ Sports', '🎭 Entertainment'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header (Hi Robert + Avatar + Notification)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppDimensions.paddingL, 16, AppDimensions.paddingL, 16),
                child: Row(
                  children: [
                    const AvatarWidget(size: 40, fallbackText: 'R'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hi Robert', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                          Text('Find event near Ibeju Lekki', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(border: Border.all(color: AppColors.borderLight), shape: BoxShape.circle),
                      child: const Icon(Icons.notifications_none_rounded, size: 20),
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for events',
                    prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                ),
              ),
            ),

            // Categories
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                      child: Text('Categories', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final active = _categoryIndex == i;
                          return ChoiceChip(
                            label: Text(_categories[i]),
                            selected: active,
                            onSelected: (_) => setState(() => _categoryIndex = i),
                            selectedColor: AppColors.primary,
                            labelStyle: AppTextStyles.labelMedium.copyWith(color: active ? AppColors.white : AppColors.textPrimary),
                            backgroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            showCheckmark: false,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Top Events (Horizontal Scroll)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Top Events in Lagos', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                        Text('View all', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 250,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, i) => _buildTopEventCard(context),
                    ),
                  ),
                ],
              ),
            ),

            // Sport Events Near You (Vertical List)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppDimensions.paddingL, 24, AppDimensions.paddingL, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sport Events Near You', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                    Text('View all', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textMuted)),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, i) => _buildListEventCard(context),
                  childCount: 5,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopEventCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EventDetailPage())),
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: Container(
                height: 120, width: double.infinity,
                color: AppColors.surfaceHover,
                child: const Icon(Icons.image_outlined, color: AppColors.textMuted), // Placeholder for concert image
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text('Thur, 19, Aug • 12:00PM', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Everlasting Worship Night 2026', style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Face pile placeholder
                      const CircleAvatar(radius: 10, backgroundColor: AppColors.primary15),
                      const SizedBox(width: 8),
                      Text('300+ Going', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                      const Spacer(),
                      Text('\$ Free', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListEventCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EventDetailPage())),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 70, height: 70,
                color: AppColors.surfaceHover,
                child: const Icon(Icons.image_outlined, color: AppColors.textMuted), // Sports image placeholder
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text('Thur, 19, Aug • 12:00PM', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 10)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Ajax FC - Goodness FC', style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}