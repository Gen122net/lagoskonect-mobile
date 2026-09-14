import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/services/auth_service.dart';

class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _error;

  bool _loading2fa = true;
  bool _busy2fa = false;
  bool _twoFactorEnabled = false;

  @override
  void initState() {
    super.initState();
    _load2faStatus();
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _load2faStatus() async {
    final response = await context.read<AuthService>().check2faStatus();
    if (!mounted) return;
    setState(() {
      if (response.isSuccess && response.data != null) {
        _twoFactorEnabled = response.data!['twoFaEnabled'] as bool? ?? false;
      }
      _loading2fa = false;
    });
  }

  Future<void> _submit() async {
    final current = _currentController.text.trim();
    final next = _newController.text.trim();
    final confirm = _confirmController.text.trim();

    if (current.isEmpty || next.isEmpty || confirm.isEmpty) {
      setState(() => _error = 'Fill in all password fields.');
      return;
    }
    if (next.length < 8) {
      setState(() => _error = 'New password must be at least 8 characters.');
      return;
    }
    if (next != confirm) {
      setState(() => _error = 'New passwords do not match.');
      return;
    }

    setState(() => _error = null);
    final response = await context.read<AuthService>().updatePassword(
          currentPassword: current,
          newPassword: next,
        );
    if (!mounted) return;
    if (!response.isSuccess) {
      setState(() =>
          _error = response.error?.message ?? 'Could not update password.');
      return;
    }
    _currentController.clear();
    _newController.clear();
    _confirmController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password updated')),
    );
  }

  Future<void> _onToggle2fa(bool wantEnabled) async {
    if (_busy2fa) return;
    if (wantEnabled) {
      await _enable2fa();
    } else {
      await _disable2fa();
    }
  }

  Future<void> _enable2fa() async {
    setState(() => _busy2fa = true);
    final auth = context.read<AuthService>();
    final setupResponse = await auth.setup2fa();
    if (!mounted) return;
    setState(() => _busy2fa = false);

    if (!setupResponse.isSuccess || setupResponse.data == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(setupResponse.error?.message ?? 'Could not start 2FA setup'),
        backgroundColor: AppColors.error,
      ));
      return;
    }

    final secret = setupResponse.data!['secret'] as String? ?? '';
    final confirmed = await _showSetupDialog(secret);
    if (!confirmed || !mounted) return;

    setState(() => _twoFactorEnabled = true);
  }

  /// Walks the user through: copy the secret into an authenticator app →
  /// enter the 6-digit code it produces → shows the one-time backup codes.
  /// Returns true once 2FA is actually confirmed & active.
  Future<bool> _showSetupDialog(String secret) async {
    final codeController = TextEditingController();
    String? dialogError;
    var submitting = false;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Set up authenticator app'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1. Add a new account in Google Authenticator, Authy, or similar, using manual entry.\n2. Enter this key:',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: SelectableText(
                      secret,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontFamily: 'monospace',
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '3. Enter the 6-digit code it shows:',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      counterText: '',
                      hintText: '123456',
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 8),
                    Text(dialogError!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: submitting ? null : () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          final code = codeController.text.trim();
                          if (code.length != 6) {
                            setDialogState(() => dialogError = 'Enter the 6-digit code');
                            return;
                          }
                          setDialogState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final response =
                              await context.read<AuthService>().confirm2fa(code: code);
                          submitting = false;
                          if (response.isSuccess && response.data != null) {
                            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
                            if (mounted) await _showBackupCodes(response.data!);
                          } else {
                            setDialogState(() => dialogError =
                                response.error?.message ?? 'Incorrect code, try again');
                          }
                        },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );

    codeController.dispose();
    return confirmed ?? false;
  }

  Future<void> _showBackupCodes(List<String> codes) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Save your backup codes'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Two-factor authentication is now on. Store these codes somewhere safe — '
              'each one lets you sign in once if you lose access to your authenticator app. '
              'They will not be shown again.',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
                border: Border.all(color: AppColors.border),
              ),
              child: SelectableText(
                codes.join('\n'),
                style: AppTextStyles.bodyMedium.copyWith(fontFamily: 'monospace', height: 1.8),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("I've saved these"),
          ),
        ],
      ),
    );
  }

  Future<void> _disable2fa() async {
    final codeController = TextEditingController();
    String? dialogError;
    var submitting = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Turn off two-factor authentication?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your current authenticator code to confirm.',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(counterText: '', hintText: '123456'),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 8),
                    Text(dialogError!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: submitting ? null : () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                  onPressed: submitting
                      ? null
                      : () async {
                          final code = codeController.text.trim();
                          if (code.length != 6) {
                            setDialogState(() => dialogError = 'Enter the 6-digit code');
                            return;
                          }
                          setDialogState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final response =
                              await context.read<AuthService>().disable2fa(code: code);
                          submitting = false;
                          if (response.isSuccess) {
                            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
                          } else {
                            setDialogState(() => dialogError =
                                response.error?.message ?? 'Incorrect code, try again');
                          }
                        },
                  child: const Text('Turn off'),
                ),
              ],
            );
          },
        );
      },
    );

    codeController.dispose();
    if (confirmed == true && mounted) {
      setState(() => _twoFactorEnabled = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Security & Password', style: AppTextStyles.headlineSmall),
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
          Text(
            'CHANGE PASSWORD',
            style: AppTextStyles.overline.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            label: 'Current password',
            controller: _currentController,
            obscure: _obscureCurrent,
            onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
          ),
          const SizedBox(height: 14),
          _PasswordField(
            label: 'New password',
            controller: _newController,
            obscure: _obscureNew,
            onToggle: () => setState(() => _obscureNew = !_obscureNew),
          ),
          const SizedBox(height: 14),
          _PasswordField(
            label: 'Confirm new password',
            controller: _confirmController,
            obscure: _obscureConfirm,
            onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: 20),
          AppButton(text: 'Update password', onPressed: _submit),
          const SizedBox(height: 32),
          Text(
            'TWO-FACTOR AUTHENTICATION',
            style: AppTextStyles.overline.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Authenticator app', style: AppTextStyles.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Require a 6-digit code from your authenticator app when signing in.',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _loading2fa || _busy2fa
                  ? const SizedBox(
                      width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : Switch(
                      value: _twoFactorEnabled,
                      onChanged: _onToggle2fa,
                      activeColor: AppColors.white,
                      activeTrackColor: AppColors.primary,
                      inactiveThumbColor: AppColors.textMuted,
                      inactiveTrackColor: AppColors.surfaceHover,
                    ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;

  const _PasswordField({
    required this.label,
    required this.controller,
    required this.obscure,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            size: 20,
            color: AppColors.textMuted,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }
}
