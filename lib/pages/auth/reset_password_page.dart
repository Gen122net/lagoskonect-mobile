import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';

class ResetPasswordPage extends StatefulWidget {
  final String resetToken;
  const ResetPasswordPage({super.key, required this.resetToken});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _obs1 = true;
  bool _obs2 = true;
  bool _submitting = false;
  String? _error;

  double get _strength {
    final p = _pass.text;
    if (p.isEmpty) return 0;
    double s = 0;
    if (p.length >= 8) s += 0.34;
    if (RegExp(r'[0-9]').hasMatch(p)) s += 0.33;
    if (RegExp(r'[!@#\$%^&*A-Za-z]').hasMatch(p) && RegExp(r'[A-Za-z]').hasMatch(p)) s += 0.33;
    return s.clamp(0.0, 1.0);
  }

  String get _strengthLabel {
    if (_strength >= 0.9) return 'Strong';
    if (_strength >= 0.5) return 'Medium';
    if (_strength > 0) return 'Weak';
    return '';
  }

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pass.text.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters');
      return;
    }
    if (_pass.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final authService = context.read<AuthService>();
    final response = await authService.resetPassword(
      resetToken: widget.resetToken,
      newPassword: _pass.text,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (response.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset successfully. Please log in.')),
      );
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
    } else {
      setState(() => _error = response.error?.message ??
          'Could not reset password. Your code may have expired — start again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Reset Password', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.primary15, shape: BoxShape.circle),
              child: const Icon(Icons.lock_reset_rounded, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text('Create New Password', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Your new password must be different from previously used passwords.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 28),
            AppTextField(
              label: 'New Password',
              hint: 'Enter New Password',
              controller: _pass,
              obscureText: _obs1,
              onChanged: (_) => setState(() => _error = null),
              suffix: IconButton(
                icon: Icon(_obs1 ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                onPressed: () => setState(() => _obs1 = !_obs1),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Password Strength', style: AppTextStyles.caption),
                const Spacer(),
                Text(
                  _strengthLabel,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: _strength >= 0.9 ? AppColors.success : AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _strength,
                minHeight: 6,
                backgroundColor: AppColors.borderLight,
                color: _strength >= 0.9 ? AppColors.success : AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.check_circle,
                    size: 14,
                    color: _pass.text.length >= 8 ? AppColors.success : AppColors.textMuted),
                const SizedBox(width: 4),
                Text('8+ Characters', style: AppTextStyles.caption),
                const SizedBox(width: 12),
                Icon(Icons.check_circle,
                    size: 14,
                    color: RegExp(r'[0-9]').hasMatch(_pass.text) &&
                        RegExp(r'[A-Za-z]').hasMatch(_pass.text)
                        ? AppColors.success
                        : AppColors.textMuted),
                const SizedBox(width: 4),
                Text('Numbers & Symbols', style: AppTextStyles.caption),
              ],
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Confirm Password',
              hint: 'Confirm your password',
              controller: _confirm,
              obscureText: _obs2,
              onChanged: (_) => setState(() => _error = null),
              suffix: IconButton(
                icon: Icon(_obs2 ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                onPressed: () => setState(() => _obs2 = !_obs2),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
            ],
            const Spacer(),
            AppButton(
              text: 'Reset Password',
              isLoading: _submitting,
              onPressed: _submit,
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false),
              child: Text('Cancel', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }
}
