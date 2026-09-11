import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  bool _profileVisibility = true;
  bool _allowDMs = false;
  bool _showOnlineStatus = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Privacy Settings', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preferences saved')));
              Navigator.pop(context);
            },
            child: Text('Save', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          Text('COMMUNITY & VISIBILITY', style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 16),

          _buildToggle(
            title: 'Profile Visibility',
            subtitle: 'Allow other AFX Connect members to find and view your public profile information.',
            value: _profileVisibility,
            onChanged: (v) => setState(() => _profileVisibility = v),
          ),

          const SizedBox(height: 24),

          _buildToggle(
            title: 'Allow Direct Messages',
            subtitle: 'Enable peer-to-peer messaging from verified community members.',
            value: _allowDMs,
            onChanged: (v) => setState(() => _allowDMs = v),
          ),

          const SizedBox(height: 24),

          _buildToggle(
            title: 'Show Online Status',
            subtitle: 'Let others know when you are active on the platform.',
            value: _showOnlineStatus,
            onChanged: (v) => setState(() => _showOnlineStatus = v),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.titleMedium),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.white,
          activeTrackColor: AppColors.primary,
          inactiveThumbColor: AppColors.textMuted,
          inactiveTrackColor: AppColors.surfaceHover,
        ),
      ],
    );
  }
}