import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';

class PhoneUpdatePage extends StatefulWidget {
  const PhoneUpdatePage({super.key});

  @override
  State<PhoneUpdatePage> createState() => _PhoneUpdatePageState();
}

class _PhoneUpdatePageState extends State<PhoneUpdatePage> {
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      setState(() => _error = 'Enter a valid phone number');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    // PATCH /users/me — the server normalises the number and rejects one that
    // another account already uses (PHONE_TAKEN) or that isn't valid.
    final response = await context.read<AuthService>().updateProfile({'phone': phone});
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phone number updated'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else {
      setState(() => _error = response.error?.message ?? 'Could not update your phone number.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final currentPhone = (user?.phone?.isNotEmpty ?? false) ? user!.phone! : 'No number on file';

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: const Text('Phone Number', style: AppTextStyles.headlineSmall),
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
                    Text('CURRENT PHONE NUMBER',
                        style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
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
                        Text(currentPhone,
                            style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              AppTextField(
                label: 'New Phone Number',
                hint: '0803 123 4567 or +44 7911 123456',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                prefix: const Icon(Icons.phone_outlined, size: 20, color: AppColors.textMuted),
                onChanged: (_) => setState(() => _error = null),
                errorText: _error,
              ),
              const SizedBox(height: 28),
              AppButton(text: 'Update Phone Number', isLoading: _isLoading, onPressed: _save),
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
                        'Use a number you can receive calls and messages on — it is used for account recovery. Numbers already registered to another account can\'t be used.',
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
