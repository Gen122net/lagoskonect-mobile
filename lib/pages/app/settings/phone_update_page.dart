import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';

class PhoneUpdatePage extends StatefulWidget {
  const PhoneUpdatePage({super.key});

  @override
  State<PhoneUpdatePage> createState() => _PhoneUpdatePageState();
}

class _PhoneUpdatePageState extends State<PhoneUpdatePage> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _isLoading = false;
  int _seconds = 0;

  // Mock current number from profile/settings
  final String _currentPhone = '+2348138577401';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid phone number'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _otpSent = true;
      _seconds = 60;
    });
    _startTimer();
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || _seconds <= 0) return false;
      setState(() => _seconds--);
      return _seconds > 0;
    });
  }

  Future<void> _verifyAndSave() async {
    if (_otpController.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 6-digit code'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Phone number updated successfully'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text('Phone Number', style: AppTextStyles.headlineSmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your Number', style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                'This is the phone number associated with your account. We\'ll use it for security alerts and recovery.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              // Current number card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLG),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CURRENT PHONE NUMBER',
                      style: AppTextStyles.overline.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary15,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.phone_android_rounded, color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _currentPhone,
                          style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              AppTextField(
                label: 'New Phone Number',
                hint: '801 234 5678',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                prefix: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('+234', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Container(width: 1, height: 20, color: AppColors.border),
                    ],
                  ),
                ),
              ),

              if (_otpSent) ...[
                const SizedBox(height: 20),
                AppTextField(
                  label: 'Verification Code',
                  hint: '6-digit code',
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  // maxLength not on AppTextField — use input format via onChanged if needed
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      _seconds > 0 ? 'Resend code in ${_seconds}s' : "Didn't get a code?",
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                    if (_seconds == 0)
                      TextButton(
                        onPressed: _sendOtp,
                        child: Text(
                          'Resend',
                          style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                        ),
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 32),

              AppButton(
                text: _otpSent ? 'Verify & Update' : 'Send Verification Code',
                isLoading: _isLoading,
                trailing: _otpSent
                    ? null
                    : const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                onPressed: _otpSent ? _verifyAndSave : _sendOtp,
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.infoBg,
                  borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.info, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Changing your phone number will require re-verification. You may be signed out of other devices.',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}