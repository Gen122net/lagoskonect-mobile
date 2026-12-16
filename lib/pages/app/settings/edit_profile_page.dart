import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/widgets/common/app_button.dart';
import 'package:lagoskonnect/widgets/common/app_text_field.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/widgets/common/image_source_sheet.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final _name = TextEditingController(text: _user?.name ?? '');
  late final _email = TextEditingController(text: _user?.email ?? '');
  late final _bio = TextEditingController(text: _user?.bio ?? '');
  late final _city = TextEditingController(text: _user?.city ?? '');
  late final _address = TextEditingController(text: _user?.address ?? '');
  DateTime? _dob;
  bool _saving = false;
  bool _uploadingAvatar = false;
  String? _error;

  dynamic get _user => context.read<AuthService>().currentUser;

  @override
  void initState() {
    super.initState();
    final dobStr = context.read<AuthService>().currentUser?.dob;
    _dob = dobStr != null ? DateTime.tryParse(dobStr) : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _bio.dispose();
    _city.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _changeAvatar() async {
    final file = await pickImageFromSheet(context);
    if (file == null || !mounted) return;

    setState(() => _uploadingAvatar = true);
    final response = await context.read<AuthService>().uploadAvatar(file);
    if (!mounted) return;
    setState(() => _uploadingAvatar = false);

    if (response.isError) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response.error?.message ?? 'Could not update your photo'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Name cannot be empty');
      return;
    }
    final email = _email.text.trim();
    if (email.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final response = await context.read<AuthService>().updateProfile({
      'name': name,
      'email': email,
      'bio': _bio.text.trim(),
      'city': _city.text.trim(),
      'address': _address.text.trim(),
      if (_dob != null)
        'dob': '${_dob!.year.toString().padLeft(4, '0')}-'
            '${_dob!.month.toString().padLeft(2, '0')}-'
            '${_dob!.day.toString().padLeft(2, '0')}',
    });

    if (!mounted) return;
    setState(() => _saving = false);

    if (response.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
      Navigator.of(context).pop();
    } else {
      setState(() => _error = response.error?.message ?? 'Could not update profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Profile Information', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        children: [
          Center(
            child: GestureDetector(
              onTap: _uploadingAvatar ? null : _changeAvatar,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Opacity(
                    opacity: _uploadingAvatar ? 0.5 : 1,
                    child: AvatarWidget(
                      imageUrl: user?.avatarUrl,
                      fallbackText: user?.name ?? '',
                      size: 88,
                    ),
                  ),
                  if (_uploadingAvatar)
                    const Positioned.fill(
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(BorderSide(color: AppColors.bg, width: 2)),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, size: 14, color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          AppTextField(label: 'Full Name', controller: _name),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            hint: 'you@example.com',
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Bio',
            controller: _bio,
            maxLines: 3,
            hint: 'Tell your neighbors a little about yourself',
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickDob,
            child: AbsorbPointer(
              child: AppTextField(
                label: 'Date of Birth',
                hint: 'Select date',
                controller: TextEditingController(
                  text: _dob != null
                      ? '${_dob!.day}/${_dob!.month}/${_dob!.year}'
                      : '',
                ),
                suffix: const Icon(Icons.calendar_today_outlined, size: 18),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(label: 'City', controller: _city),
          const SizedBox(height: 16),
          AppTextField(label: 'Address', controller: _address, maxLines: 2),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
          ],
          const SizedBox(height: 28),
          AppButton(text: 'Save Changes', isLoading: _saving, onPressed: _save),
        ],
      ),
    );
  }
}
