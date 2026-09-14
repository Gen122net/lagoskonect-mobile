import 'package:flutter/material.dart';
import 'package:lagoskonnect/core/constants/app_colors.dart';
import 'package:lagoskonnect/core/constants/app_dimensions.dart';
import 'package:lagoskonnect/core/constants/app_text_styles.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      image: 'assets/images/Onboarding1.png',
      title: 'Connecting With The\nPeople',
      subtitle:
          'Join your LGA discussions and voice your opinions on matters that affect you. Your perspective shapes the future.',
    ),
    _OnboardingSlide(
      image: 'assets/images/Onboarding2.png',
      title: 'Share Opportunities Within\nCommunity',
      subtitle:
          'Bringing residents, leaders, youth, and businesses closer to the conversations that shape daily life.',
    ),
    _OnboardingSlide(
      image: 'assets/images/Onboarding3.png',
      title: 'Share Minds & Business\nOpportunity',
      subtitle:
          'Encouraging practical collaboration between Lagos West, Lagos Central and Lagos East.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    // The welcome step is what records completion (locally + on the server).
    Navigator.of(context).pushReplacementNamed('/welcome');
  }

  void _onNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFirst = _currentPage == 0;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF009B32), Color(0xFF005A24)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4),
                  child: TextButton(
                    onPressed: _finishOnboarding,
                    child: Text(
                      'Skip',
                      style: AppTextStyles.labelMedium
                          .copyWith(color: AppColors.white),
                    ),
                  ),
                ),
              ),

              // Slides
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, i) => _buildSlide(_slides[i]),
                ),
              ),

              // Dots indicator
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    final active = i == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 6,
                      width: active ? 24 : 6,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.white
                            : AppColors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),

              // CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.paddingL,
                  0,
                  AppDimensions.paddingL,
                  AppDimensions.paddingL,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: _onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0x332D8C51),
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      side: BorderSide(
                          color: AppColors.white.withValues(alpha: 0.2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AppDimensions.borderRadiusFull),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isFirst) ...[
                          const Icon(Icons.send_rounded, size: 16),
                          const SizedBox(width: 8),
                        ],
                        Text(isFirst ? 'Get started' : 'Next'),
                        if (!isFirst) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 16),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlide(_OnboardingSlide slide) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
      child: Column(
        children: [
          const SizedBox(height: 8),
          // Image (phone mockup collage)
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              child: Image.asset(
                slide.image,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppDimensions.borderRadiusLG),
                  ),
                  child: const Icon(
                    Icons.image_outlined,
                    color: AppColors.white,
                    size: 80,
                  ),
                ),
              ),
            ),
          ),

          // Text
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.displaySmall.copyWith(
                    color: AppColors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  slide.subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.white.withValues(alpha: 0.85),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlide {
  final String image;
  final String title;
  final String subtitle;

  const _OnboardingSlide({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}
