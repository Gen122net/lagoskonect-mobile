import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lagoskonnect/services/auth_service.dart';
import 'package:lagoskonnect/services/storage_service.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';
import 'package:lagoskonnect/widgets/common/app_logo.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..forward();

    _bootstrap();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await Future.delayed(const Duration(milliseconds: 2600));
    if (!mounted) return;

    final authService = context.read<AuthService>();
    final storage = context.read<StorageService>();

    if (!authService.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    // A fresh process only has the token + a userId from storage — the
    // in-memory `currentUser` (name, LGA, …) is populated by login/register
    // and is otherwise empty. Restore it before showing any authed screen.
    await authService.fetchCurrentUser();
    if (!mounted) return;

    if (storage.hasSeenWelcome) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      // Signed up but hasn't finished the welcome flow — resume it.
      Navigator.of(context).pushReplacementNamed('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              Color(0xFF0A9E3A), // Vibrant inner green
              AppColors.primary,
              Color(0xFF045418), // Deep edge green
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              // Premium Glowing Logo
              Stack(
                alignment: Alignment.center,
                children: [
                  // The blurred white glow
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.6),
                          blurRadius: 60,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  // The actual logo
                  const AppLogo(size: 120),
                ],
              ),
              const Spacer(),

              // Animated Loading Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: AnimatedBuilder(
                  animation: _progressController,
                  builder: (context, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progressController.value,
                        minHeight: 4,
                        backgroundColor: AppColors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.white),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'INITIALIZING PLATFORM...',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.white,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}