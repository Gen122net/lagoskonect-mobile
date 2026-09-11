import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_logo.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';
import 'package:lagoskonnect/widgets/common/auth_header.dart';
import 'package:lagoskonnect/widgets/common/social_divider.dart';
import 'package:lagoskonnect/pages/auth/forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final response = await authService.login(
      identifier: _identifierController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      final authData = response.data!;
      if (authData.requires2FA == true &&
          authData.partialToken != null &&
          authData.partialToken!.isNotEmpty) {
        Navigator.of(context).pushNamed('/login/2fa', arguments: authData.partialToken);
      } else {
        final next = authData.user.hasSeenWelcome ? '/home' : '/onboarding';
        Navigator.of(context).pushNamedAndRemoveUntil(next, (route) => false);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error?.message ?? 'Login failed'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const AuthHeader(showBack: false, showLanguage: true),

                const SizedBox(height: AppDimensions.paddingXXL),

                // Large centered logo block (matches Figma)
                Center(
                  child: Column(
                    children: [
                      AppLogo(size: AppDimensions.logoAuth),
                      const SizedBox(height: 8),
                      Text(
                        'LagosKonect',
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppDimensions.paddingXXL),

                Text('Welcome Back', style: AppTextStyles.displaySmall),
                const SizedBox(height: 6),
                Text(
                  'Welcome back! Please enter your details.',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),

                const SizedBox(height: AppDimensions.paddingXL),

                AppTextField(
                  label: 'Email, Phone or Username',
                  hint: 'Enter your email, phone, or username',
                  controller: _identifierController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v != null && v.trim().isNotEmpty ? null : 'Enter your email, phone, or username',
                ),

                const SizedBox(height: AppDimensions.paddingM),

                AppTextField(
                  label: 'Password',
                  hint: '••••••••',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  validator: (v) =>
                      v != null && v.length >= 6 ? null : 'Password must be at least 6 characters',
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Forgot Password?',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                    ),
                  ),
                ),

                const SizedBox(height: AppDimensions.paddingL),

                AppButton(
                  text: 'Login',
                  isLoading: authService.isLoading,
                  onPressed: _login,
                ),

                const SizedBox(height: AppDimensions.paddingL),
                const SocialDivider(),
                const SizedBox(height: AppDimensions.paddingL),

                // Google button
                Center(
                  child: InkWell(
                    onTap: () {
                      // TODO: Google sign-in when ready
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.white,
                      ),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/google.png',
                        width: 22,
                        height: 22,
                        errorBuilder: (_, __, ___) => const Text(
                          'G',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: Color(0xFF4285F4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppDimensions.paddingXL),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed('/register'),
                      child: Text(
                        'Sign Up',
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppDimensions.paddingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}