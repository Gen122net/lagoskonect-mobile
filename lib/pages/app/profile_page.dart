import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/pages/app/settings/edit_profile_page.dart';
import 'package:lagoskonnect/pages/app/settings/language_page.dart';
import 'package:lagoskonnect/pages/app/settings/privacy_page.dart';
import 'package:lagoskonnect/pages/app/settings/security_page.dart';
import 'package:lagoskonnect/pages/app/settings/phone_update_page.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/widgets/common/app_drawer.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _togglingNotif = false;

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _togglingNotif = true);
    final response = await context.read<AuthService>().updateNotifPrefs({'official': value});
    if (!mounted) return;
    setState(() => _togglingNotif = false);
    if (response.isError) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not update notification setting'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final name = user?.name.isNotEmpty == true ? user!.name : 'User';
    final lga = user?.lgaName ?? 'Lagos State';
    final phone = user?.phone?.isNotEmpty == true ? user!.phone! : 'Not added';
    final joined = _formatDate(user?.createdAt);
    final status = user?.status ?? 'pending';

    return Scaffold(
      backgroundColor: AppColors.bg,
      drawer: const AppDrawer(currentRoute: '/profile'),
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('Profile', style: AppTextStyles.headlineSmall),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.paddingL,
          8,
          AppDimensions.paddingL,
          32,
        ),
        children: [
          Center(
            child: AvatarWidget(
              imageUrl: user?.avatarUrl,
              fallbackText: name,
              size: 104,
            ),
          ),
          const SizedBox(height: 12),
          Text(name,
              textAlign: TextAlign.center, style: AppTextStyles.headlineMedium),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 15, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(lga,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _statusBg(status),
                borderRadius:
                    BorderRadius.circular(AppDimensions.borderRadiusFull),
              ),
              child: Text(status.toUpperCase(),
                  style: AppTextStyles.overline
                      .copyWith(color: _statusFg(status))),
            ),
          ),
          const SizedBox(height: 28),
          _sectionLabel('ACCOUNT'),
          _ProfileTile(
            icon: Icons.person_outline_rounded,
            title: 'Profile Information',
            subtitle: name,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EditProfilePage()),
            ),
          ),
          _ProfileTile(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            subtitle: phone,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PhoneUpdatePage()),
            ),
          ),
          _ProfileTile(
            icon: Icons.notifications_none_rounded,
            title: 'Push Notifications',
            subtitle: 'Manage your alerts',
            trailing: _togglingNotif
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Switch(
                    value: user?.notifPrefs.official ?? true,
                    onChanged: _toggleNotifications,
                    activeThumbColor: AppColors.white,
                    activeTrackColor: AppColors.primary,
                  ),
          ),
          const SizedBox(height: 18),
          _sectionLabel('PREFERENCES'),
          _ProfileTile(
            icon: Icons.language_rounded,
            title: 'Change Language',
            subtitle: 'Current: English',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LanguagePage()),
            ),
          ),
          _ProfileTile(
            icon: Icons.shield_outlined,
            title: 'Privacy Settings',
            subtitle: 'Secure your account data',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PrivacyPage()),
            ),
          ),
          _ProfileTile(
            icon: Icons.lock_outline_rounded,
            title: 'Security & Password',
            subtitle: 'Manage account security',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SecurityPage()),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Member since $joined',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () async {
              await context.read<AuthService>().logout();
              if (context.mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (_) => false);
              }
            },
            icon: const Icon(Icons.logout_rounded,
                color: AppColors.error, size: 18),
            label: Text('Log Out',
                style:
                    AppTextStyles.labelMedium.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'active':
        return AppColors.successBg;
      case 'suspended':
        return AppColors.errorBg;
      default:
        return AppColors.warningBg;
    }
  }

  Color _statusFg(String status) {
    switch (status) {
      case 'active':
        return AppColors.success;
      case 'suspended':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  static String _formatDate(String? value) {
    final date = DateTime.tryParse(value ?? '');
    if (date == null) return 'your join date';
    return '${date.day} ${_month(date.month)} ${date.year}';
  }

  static String _month(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(text,
            style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
      );
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Icon(icon, color: AppColors.primary, size: 22),
        title: Text(title, style: AppTextStyles.titleSmall),
        subtitle: Text(subtitle,
            style:
                AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
        trailing: trailing ??
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      ),
    );
  }
}
