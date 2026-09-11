import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';
import 'package:lagoskonnect/pages/auth/forgot_otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Forget Password', style: AppTextStyles.headlineSmall),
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
                "Enter your registered phone number below. We'll send a 6-digit verification code to reset your password.",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              AppTextField(
                label: 'Phone Number',
                hint: '801 234 5678',
                controller: _phone,
                keyboardType: TextInputType.phone,
                prefix: const Icon(Icons.phone_outlined, size: 20, color: AppColors.textMuted),
              ),
              const Spacer(),
              AppButton(
                text: 'Send OTP',
                trailing: const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ForgotOtpPage(phone: _phone.text.trim()),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Text.rich(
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
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}