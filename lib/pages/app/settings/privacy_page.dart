import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

// Only `profileVisibility` is a real, server-backed privacy setting today
// (PATCH /users/me/privacy) — everything else in the Figma privacy screen
// (allow DMs, share activity, analytics toggles, download data, deactivate
// account) has no backend support yet, so it isn't faked here.
const _visibilityOptions = [
  (
    value: 'public',
    label: 'Public',
    subtitle: 'Anyone on LagosKonect can find and view your profile.',
  ),
  (
    value: 'members',
    label: 'Community members',
    subtitle: 'Only verified members of your LGA can view your profile.',
  ),
  (
    value: 'private',
    label: 'Private',
    subtitle: 'Your profile is hidden from search and other members.',
  ),
];

class _PrivacyPageState extends State<PrivacyPage> {
  late String _visibility =
      context.read<AuthService>().currentUser?.profileVisibility ?? 'public';
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    final response = await context
        .read<AuthService>()
        .updatePrivacy(profileVisibility: _visibility);
    if (!mounted) return;
    setState(() => _saving = false);

    if (response.isSuccess) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Preferences saved')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not save preferences'),
        backgroundColor: AppColors.error,
      ));
    }
  }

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
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          Text('COMMUNITY & VISIBILITY',
              style:
                  AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 6),
          Text(
            'Who can find and view your public profile information.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          for (final option in _visibilityOptions) ...[
            _VisibilityTile(
              label: option.label,
              subtitle: option.subtitle,
              selected: _visibility == option.value,
              onTap: () => setState(() => _visibility = option.value),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          AppButton(text: 'Save', isLoading: _saving, onPressed: _save),
        ],
      ),
    );
  }
}

class _VisibilityTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _VisibilityTile({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary15 : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppTextStyles.titleMedium
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
