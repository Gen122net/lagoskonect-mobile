import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    // Fallbacks for display
    final name = user?.displayName ?? 'John Doe';
    final handle = '@${name.replaceAll(' ', '_').toLowerCase()}';

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.primary, // Matches cover photo
        elevation: 0,
        centerTitle: true,
        title: Text('My Profile', style: AppTextStyles.headlineSmall.copyWith(color: AppColors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: AppColors.white),
            onPressed: () {},
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Cover and Overlapping Avatar
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Cover Photo
                Container(
                  height: 100,
                  width: double.infinity,
                  color: AppColors.primary,
                ),
                // Avatar
                Positioned(
                  bottom: -40,
                  left: AppDimensions.paddingL,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.bg, width: 4),
                    ),
                    child: AvatarWidget(
                      imageUrl: user?.avatarUrl,
                      fallbackText: name,
                      size: 80,
                    ),
                  ),
                ),
                // Edit Button
                Positioned(
                  bottom: -30,
                  right: AppDimensions.paddingL,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.textPrimary),
                    label: Text('Edit Profile', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textPrimary)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.borderRadiusFull)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50), // Spacing for overlapping avatar

            // User Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(name, style: AppTextStyles.headlineMedium),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary15,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.verified, size: 12, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text('Verified', style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontSize: 10)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(handle, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),

                  // Tags Row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip(Icons.location_on_outlined, 'Alimosho'),
                      _infoChip(Icons.calendar_today_outlined, 'Joined 4 August 2026'),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                        ),
                        child: Text('active', style: AppTextStyles.labelSmall.copyWith(color: AppColors.success)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: AppColors.borderLight, height: 1),

            // Stats Row
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(child: _statColumn('3', 'REELS\nUPLOADED')),
                  Container(width: 1, height: 40, color: AppColors.borderLight),
                  Expanded(child: _statColumn('18', 'TOTAL\nLIKES')),
                  Container(width: 1, height: 40, color: AppColors.borderLight),
                  Expanded(child: _statColumn('1', 'month\nMEMBER SINCE')),
                ],
              ),
            ),
            const Divider(color: AppColors.borderLight, height: 1),

            // My Reels Section
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('My Reels (3)'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _buildReelThumbnail(),
                    ),
                  ),
                ],
              ),
            ),

            // Account Info Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Account Info'),
                  const SizedBox(height: 12),
                  _accountInfoTile(Icons.phone_outlined, 'PHONE', '--'),
                  _accountInfoTile(Icons.email_outlined, 'EMAIL', user?.email ?? 'johndoe@gmail.com'),
                  _accountInfoTile(Icons.location_on_outlined, 'LGA', 'Alimosho'),
                  _accountInfoTile(Icons.calendar_today_outlined, 'MEMBER SINCE', '4 August 2026'),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _statColumn(String value, String label) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMedium),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.overline.copyWith(color: AppColors.textMuted, fontSize: 9, height: 1.2),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(width: 4, height: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(title, style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildReelThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
      child: Container(
        width: 110,
        color: AppColors.surfaceHover,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Center(child: Icon(Icons.image_outlined, color: AppColors.textMuted)),
            // Play icon
            const Center(child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 32)),
            // Top right time
            Positioned(
              top: 6, right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                child: const Text('0:24', style: TextStyle(color: Colors.white, fontSize: 9)),
              ),
            ),
            // Bottom stats
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.favorite, color: Colors.redAccent, size: 10),
                        SizedBox(width: 2),
                        Text('5', style: TextStyle(color: Colors.white, fontSize: 9)),
                        SizedBox(width: 6),
                        Icon(Icons.chat_bubble, color: Colors.white, size: 10),
                        SizedBox(width: 2),
                        Text('15', style: TextStyle(color: Colors.white, fontSize: 9)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text('Happy New Month 🥳', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontSize: 9)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
                const SizedBox(height: 2),
                Text(value, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}