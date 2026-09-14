import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';
import 'package:lagoskonnect/pages/auth/forgot_otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _identifier = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _identifier.text.trim();
    if (value.isEmpty) {
      setState(() => _error = 'Enter your phone number or email');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    final authService = context.read<AuthService>();
    final response = await authService.forgotPassword(identifier: value);

    if (!mounted) return;
    setState(() => _sending = false);

    if (response.isSuccess) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ForgotOtpPage(phone: value),
        ),
      );
    } else {
      setState(() => _error = response.error?.message ?? 'Could not send code. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Forget Password', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: AppColors.primary15, shape: BoxShape.circle),
                child: const Icon(Icons.lock_reset_rounded, size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              Text('Recover Your Account', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 8),
              Text(
                "Enter your registered phone number or email. We'll send a 6-digit verification code to reset your password.",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              AppTextField(
                label: 'Phone Number or Email',
                hint: '801 234 5678',
                controller: _identifier,
                keyboardType: TextInputType.emailAddress,
                prefix: const Icon(Icons.person_outline_rounded, size: 20, color: AppColors.textMuted),
                errorText: _error,
              ),
              const Spacer(),
              AppButton(
                text: 'Send OTP',
                isLoading: _sending,
                trailing: const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Text.rich(
                  TextSpan(
                    text: 'Remember your password? ',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    children: [
                      TextSpan(
                        text: 'Login',
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
