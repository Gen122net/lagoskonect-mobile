import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _lgaIdController = TextEditingController();
  final _referralCodeController = TextEditingController();
  bool _obscurePassword = true;
  String? _selectedLgaId;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _lgaIdController.dispose();
    _referralCodeController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final response = await authService.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
      lgaId: _selectedLgaId ?? '',
      referrerId: int.tryParse(_referralCodeController.text),
    );

    if (response.isSuccess && response.data != null) {
      final authResponse = response.data!;
      if (authResponse.requires2FA == true) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login/2fa', (route) => false);
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.error?.message ?? 'Registration failed')),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create Account', style: AppTextStyles.displayMedium),
                const SizedBox(height: 8),
                Text('Join Lagos Konnect to engage with your community',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppDimensions.paddingXL),
                _buildTextField('Full Name', _nameController, 'Enter your full name'),
                _buildTextField('Email', _emailController, 'you@example.com',
                    type: TextInputType.emailAddress),
                _buildTextField('Phone', _phoneController, '080XXXXXXXX',
                    type: TextInputType.phone),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: '••••••••',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD)),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (v) => v != null && v.length >= 6
                      ? null
                      : 'Password must be at least 6 characters',
                ),
                const SizedBox(height: AppDimensions.paddingM),
                DropdownButtonFormField<String>(
                  value: _selectedLgaId,
                  decoration: InputDecoration(
                    labelText: 'LGA',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD)),
                  ),
                  items: const [
                    DropdownMenuItem(value: '1', child: Text('Apapa')),
                    DropdownMenuItem(value: '2', child: Text('Mushin')),
                    DropdownMenuItem(value: '3', child: Text('Victoria Island')),
                  ],
                  onChanged: (v) => setState(() => _selectedLgaId = v),
                  validator: (v) => v != null ? null : 'Please select an LGA',
                ),
                const SizedBox(height: AppDimensions.paddingM),
                TextFormField(
                  controller: _referralCodeController,
                  decoration: InputDecoration(
                    labelText: 'Referral Code (optional)',
                    hintText: 'Enter referral code',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD)),
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingXL),
                AppButton(
                  text: 'Create Account',
                  isLoading: authService.isLoading,
                  onPressed: _register,
                ),
                const SizedBox(height: AppDimensions.paddingM),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? '),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushNamed('/login'),
                      child: Text('Sign In',
                          style: TextStyle(
                              color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint,
      {TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMD)),
        ),
        keyboardType: type,
        validator: (v) => v != null && v.trim().isNotEmpty ? null : 'This field is required',
      ),
    );
  }
}
