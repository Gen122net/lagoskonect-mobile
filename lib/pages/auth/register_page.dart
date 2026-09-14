import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/lga_service.dart';
import 'package:lagoskonnect/models/lga.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';
import 'package:lagoskonnect/widgets/common/app_dropdown_field.dart';
import 'package:lagoskonnect/widgets/common/auth_header.dart';
import 'package:lagoskonnect/widgets/common/social_divider.dart';
import 'package:lagoskonnect/pages/auth/verify_otp_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // Split names to match Figma
  final _surnameController = TextEditingController();
  final _firstNameController = TextEditingController();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  int? _selectedLgaId;
  String? _selectedGender;

  List<LGA> _lgas = [];
  bool _loadingLgas = true;

  @override
  void initState() {
    super.initState();
    _fetchLgas();
  }

  Future<void> _fetchLgas() async {
    final response = await context.read<LgaService>().fetchLgas();
    if (!mounted) return;
    setState(() {
      if (response.isSuccess && response.data != null) {
        _lgas = response.data!;
      }
      _loadingLgas = false;
    });
  }

  @override
  void dispose() {
    _surnameController.dispose();
    _firstNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = Provider.of<AuthService>(context, listen: false);

    // Combine names for the API
    final fullName = '${_firstNameController.text.trim()} ${_surnameController.text.trim()}';

    final response = await authService.register(
      name: fullName,
      email: _emailController.text.trim(),
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      lgaId: _selectedLgaId ?? 0,
      // TODO: If your API needs Gender, add it to your register method parameters
      // gender: _selectedGender,
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerifyOtpPage(
            userId: response.data!.userId,
            email: response.data!.email,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error?.message ?? 'Registration failed'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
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
                const AuthHeader(showBack: true, showLanguage: true),
                const SizedBox(height: AppDimensions.paddingXXL),

                Text('Create Account', style: AppTextStyles.displaySmall),
                const SizedBox(height: 6),
                Text(
                  'Join the Lagos Konect Community',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),

                const SizedBox(height: AppDimensions.paddingXL),

                AppTextField(
                  label: 'Surname',
                  hint: 'Enter your surname',
                  controller: _surnameController,
                  validator: (v) => v != null && v.trim().isNotEmpty ? null : 'Required',
                ),
                const SizedBox(height: AppDimensions.paddingM),

                AppTextField(
                  label: 'First Name',
                  hint: 'Enter your first name',
                  controller: _firstNameController,
                  validator: (v) => v != null && v.trim().isNotEmpty ? null : 'Required',
                ),
                const SizedBox(height: AppDimensions.paddingM),

                AppDropdownField<int>(
                  label: 'Local Government Area',
                  hint: _loadingLgas ? 'Loading areas…' : 'Select your area',
                  value: _selectedLgaId,
                  prefix: const Icon(Icons.location_on_outlined, size: 20, color: AppColors.textMuted),
                  items: [
                    for (final lga in _lgas)
                      DropdownMenuItem(value: lga.id, child: Text(lga.name)),
                  ],
                  onChanged: _loadingLgas ? null : (v) => setState(() => _selectedLgaId = v),
                  validator: (v) => v != null ? null : 'Please select an LGA',
                ),
                const SizedBox(height: AppDimensions.paddingM),

                AppDropdownField<String>(
                  label: 'Gender',
                  hint: 'Select Gender',
                  value: _selectedGender,
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                  ],
                  onChanged: (v) => setState(() => _selectedGender = v),
                  validator: (v) => v != null ? null : 'Please select a gender',
                ),
                const SizedBox(height: AppDimensions.paddingM),

                AppTextField(
                  label: 'Username',
                  hint: 'e.g. john_doe',
                  controller: _usernameController,
                  validator: (v) => v != null && v.trim().isNotEmpty ? null : 'Required',
                ),
                const SizedBox(height: AppDimensions.paddingM),

                AppTextField(
                  label: 'Email Address',
                  hint: 'you@example.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: AppDimensions.paddingM),

                AppTextField(
                  label: 'Password',
                  hint: 'Create a password',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  helperText: 'Must be at least 8 characters',
                  validator: (v) => v != null && v.length >= 8 ? null : 'Password too short',
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),

                const SizedBox(height: AppDimensions.paddingXL),

                AppButton(
                  text: 'Sign Up',
                  isLoading: authService.isLoading,
                  onPressed: _register,
                ),

                const SizedBox(height: AppDimensions.paddingL),
                const SocialDivider(),
                const SizedBox(height: AppDimensions.paddingL),

                // Google button
                Center(
                  child: InkWell(
                    onTap: () {}, // Stub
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
                        errorBuilder: (_, __, ___) => const Text('G', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Color(0xFF4285F4))),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppDimensions.paddingL),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(), // Goes back to login
                      child: Text(
                        'Login',
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Center(
                  child: Text.rich(
                    TextSpan(
                      text: 'By signing up, you agree to our ',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                      children: [
                        TextSpan(
                          text: 'Terms of Service.',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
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