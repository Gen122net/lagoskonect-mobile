import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/pages/auth/reset_password_page.dart';

class ForgotOtpPage extends StatefulWidget {
  final String phone;
  const ForgotOtpPage({super.key, required this.phone});

  @override
  State<ForgotOtpPage> createState() => _ForgotOtpPageState();
}

class _ForgotOtpPageState extends State<ForgotOtpPage> {
  final _ctrls = List.generate(6, (_) => TextEditingController());
  final _nodes = List.generate(6, (_) => FocusNode());
  int _seconds = 54;
  Timer? _timer;
  bool _verifying = false;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 54);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 0) {
        t.cancel();
        setState(() {});
        return;
      }
      setState(() => _seconds--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _ctrls) c.dispose();
    for (final n in _nodes) n.dispose();
    super.dispose();
  }

  String get _code => _ctrls.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_code.length < 6) {
      setState(() => _error = 'Enter the full 6-digit code');
      return;
    }

    setState(() {
      _verifying = true;
      _error = null;
    });

    final authService = context.read<AuthService>();
    final response = await authService.verifyIdentity(
      identifier: widget.phone,
      otp: _code,
    );

    if (!mounted) return;
    setState(() => _verifying = false);

    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResetPasswordPage(resetToken: response.data!),
        ),
      );
    } else {
      setState(() => _error = response.error?.message ?? 'Invalid or expired code');
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    final authService = context.read<AuthService>();
    final response = await authService.forgotPassword(identifier: widget.phone);
    if (!mounted) return;
    setState(() => _resending = false);

    if (response.isSuccess) {
      for (final c in _ctrls) c.clear();
      setState(() => _error = null);
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new code has been sent')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.error?.message ?? 'Could not resend code')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mins = (_seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_seconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('OTP Verification', style: AppTextStyles.headlineSmall),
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
              child: const Icon(Icons.sms_outlined, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text('OTP Verification', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                text: 'A 6-digit code has been sent to ',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                children: [
                  TextSpan(
                    text: widget.phone.isEmpty ? 'your phone' : widget.phone,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) {
                return SizedBox(
                  width: 48, height: 56,
                  child: TextField(
                    controller: _ctrls[i],
                    focusNode: _nodes[i],
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      counterText: '',
                      enabledBorder: _error != null
                          ? OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.error),
                            )
                          : null,
                    ),
                    onChanged: (v) {
                      if (_error != null) setState(() => _error = null);
                      if (v.isNotEmpty && i < 5) _nodes[i + 1].requestFocus();
                      if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                      if (v.isNotEmpty && i == 5 && _code.length == 6) _verify();
                    },
                  ),
                );
              }),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
            ],
            const SizedBox(height: 20),
            Text('Resend code in', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _timeBox(mins, 'MIN'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(':', style: AppTextStyles.headlineMedium.copyWith(color: AppColors.primary)),
                ),
                _timeBox(secs, 'SEC'),
              ],
            ),
            const Spacer(),
            AppButton(
              text: 'Verify Code',
              isLoading: _verifying,
              trailing: const Icon(Icons.verified_outlined, size: 18, color: Colors.white),
              onPressed: _verify,
            ),
            const SizedBox(height: 12),
            AppButton(
              text: "Didn't receive a code? Resend",
              variant: AppButtonVariant.outline,
              isLoading: _resending,
              onPressed: _seconds == 0 ? _resend : null,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _timeBox(String value, String label) {
    return Column(
      children: [
        Container(
          width: 56, height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary15,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(value, style: AppTextStyles.headlineSmall.copyWith(color: AppColors.primary)),
        ),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.overline.copyWith(color: AppColors.textMuted)),
      ],
    );
  }
}
