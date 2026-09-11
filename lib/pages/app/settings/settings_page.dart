import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/pages/app/settings/privacy_page.dart';
import 'package:lagoskonnect/pages/app/settings/security_page.dart';
import 'package:lagoskonnect/pages/app/settings/language_page.dart';
import 'package:lagoskonnect/pages/app/settings/phone_update_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Settings', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          _SettingsTile(
            icon: Icons.language_rounded,
            title: 'Language Settings',
            subtitle: 'Choose your preferred language',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LanguagePage()),
            ),
          ),
          _SettingsTile(
            icon: Icons.lock_outline_rounded,
            title: 'Privacy Settings',
            subtitle: 'Manage profile visibility & DMs',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPage())),
          ),
          _SettingsTile(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            subtitle: 'Update your registered phone',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PhoneUpdatePage()),
            ),
          ),
          _SettingsTile(
            icon: Icons.shield_outlined,
            title: 'Security & Password',
            subtitle: 'Update password & secure account',
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SecurityPage())),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary15,
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        title: Text(title, style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      ),
    );
  }
}