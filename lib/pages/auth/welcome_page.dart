import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_logo.dart';

/// Final step of the post-sign-up flow: personalised greeting, then into the
/// dashboard. Reads the name / LGA from the signed-in user; the optional
/// constructor args are only for previews.
class WelcomePage extends StatefulWidget {
  final String? firstName;
  final String? lgaName;

  const WelcomePage({super.key, this.firstName, this.lgaName});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool _finishing = false;

  String get _firstName {
    if (widget.firstName != null && widget.firstName!.isNotEmpty) {
      return widget.firstName!;
    }
    final name = context.read<AuthService>().currentUser?.name.trim() ?? '';
    return name.isEmpty ? 'there' : name.split(' ').first;
  }

  String get _lgaName {
    if (widget.lgaName != null && widget.lgaName!.isNotEmpty) {
      return widget.lgaName!;
    }
    return context.read<AuthService>().currentUser?.lgaName ?? 'your area';
  }

  Future<void> _getStarted() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await context.read<AuthService>().markWelcomeSeen();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final firstName = _firstName;
    final lgaName = _lgaName;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const AppLogo(size: 72),
              const SizedBox(height: AppDimensions.paddingXL),
              Text.rich(
                TextSpan(
                  text: 'Welcome ',
                  style: AppTextStyles.displaySmall,
                  children: [
                    TextSpan(
                      text: '$firstName!',
                      style: AppTextStyles.displaySmall
                          .copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary15,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.borderRadiusFull),
                ),
                child: Text(
                  '${lgaName.toUpperCase()} LGA',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "You're now connected to the heart of\nyour local government.",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimensions.paddingXL),
              _FeatureCard(
                icon: Icons.campaign_outlined,
                title: 'Stay Informed',
                subtitle: 'Get real-time updates on local projects and policies.',
              ),
              const SizedBox(height: 10),
              _FeatureCard(
                icon: Icons.forum_outlined,
                title: 'Participate',
                subtitle: 'Join discussions and share your views with neighbors.',
              ),
              const SizedBox(height: 10),
              _FeatureCard(
                icon: Icons.account_balance_outlined,
                title: 'Direct Contact',
                subtitle: 'Communicate directly with your LGA leadership.',
              ),
              const Spacer(),
              AppButton(
                text: 'Get Started',
                isLoading: _finishing,
                trailing: const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                onPressed: _getStarted,
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  text: 'Not in $lgaName? ',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  children: [
                    TextSpan(
                      text: 'Change LGA',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.paddingL),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
        border: Border.all(color: AppColors.border),
        color: AppColors.surface,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary15,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleSmall),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
