import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class TwoFactorPage extends StatefulWidget {
  final String? partialToken;

  const TwoFactorPage({super.key, this.partialToken});

  @override
  State<TwoFactorPage> createState() => _TwoFactorPageState();
}

class _TwoFactorPageState extends State<TwoFactorPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.partialToken == null || widget.partialToken!.isEmpty) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final response = await authService.verify2fa(
      partialToken: widget.partialToken!,
      code: _codeController.text.trim(),
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      final next = response.data!.user.hasSeenWelcome ? '/home' : '/onboarding';
      Navigator.of(context).pushNamedAndRemoveUntil(next, (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.error?.message ?? '2FA verification failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Two-Factor Authentication', style: AppTextStyles.displayMedium),
                const SizedBox(height: 8),
                Text('Enter the 6-digit code from your authenticator app',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppDimensions.paddingXL),
                TextFormField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    labelText: 'Authentication Code',
                    hintText: '123456',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD)),
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 6,
                  validator: (v) => v != null && v.trim().length == 6
                      ? null
                      : 'Please enter a 6-digit code',
                ),
                const SizedBox(height: AppDimensions.paddingL),
                AppButton(
                  text: 'Verify',
                  isLoading: authService.isLoading,
                  onPressed: _verify,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
