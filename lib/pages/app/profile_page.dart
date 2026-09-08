import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/models/user.dart';
import 'package:lagoskonnect/widgets/common/avatar.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? _user;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);
    
    if (authService.currentUser != null) {
      setState(() {
        _user = authService.currentUser;
        _isLoading = false;
      });
    } else {
      final response = await authService.fetchCurrentUser();
      if (response.isSuccess && response.data != null) {
        setState(() {
          _user = response.data;
          _errorMessage = null;
        });
      } else {
        setState(() => _errorMessage = response.error?.message ?? 'Failed to load profile');
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : _user == null
                  ? const Center(child: Text('No user data'))
                  : ListView(
                      padding: const EdgeInsets.all(AppDimensions.paddingM),
                      children: [
                        _buildHeader(),
                        const SizedBox(height: AppDimensions.paddingL),
                        _buildStats(),
                        const SizedBox(height: AppDimensions.paddingL),
                        _buildMenu(),
                      ],
                    ),
    );
  }

  Widget _buildHeader() {
    final user = _user!;
    return Column(
      children: [
        AvatarWidget(
          imageUrl: user.avatarUrl,
          size: AppDimensions.avatarXL,
          fallbackText: user.displayName,
        ),
        const SizedBox(height: AppDimensions.paddingM),
        Text(
          user.displayName,
          style: AppTextStyles.headlineMedium,
          textAlign: TextAlign.center,
        ),
        if (user.username != null)
          Text(
            '@${user.username}',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
        if (user.bio != null && user.bio!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              user.bio!,
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: AppDimensions.paddingM),
        Text(
          '${user.referralCount} referrals',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStat('Posts', '12'),
        _buildStat('Followers', '1.2K'),
        _buildStat('Following', '48'),
      ],
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineSmall),
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
      ],
    );
  }

  Widget _buildMenu() {
    final items = [
      MenuItem(Icons.person_outline, 'My Profile', () {}),
      MenuItem(Icons.settings_outlined, 'Settings', () {}),
      MenuItem(Icons.help_outline, 'Help', () {}),
      MenuItem(Icons.info_outline, 'About', () {}),
      MenuItem(Icons.logout, 'Logout', () {
        Provider.of<AuthService>(context, listen: false).logout();
        Navigator.pushReplacementNamed(context, '/login');
      }),
    ];

    return Column(
      children: items.map((item) => ListTile(
        leading: Icon(item.icon, color: AppColors.textSecondary),
        title: Text(item.label, style: AppTextStyles.titleMedium),
        onTap: item.onTap,
      )).toList(),
    );
  }
}

class MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  MenuItem(this.icon, this.label, this.onTap);
}
