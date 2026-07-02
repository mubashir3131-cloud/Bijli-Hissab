// lib/screens/onboarding/intro_slider_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';

class IntroSliderScreen extends StatefulWidget {
  const IntroSliderScreen({super.key});

  @override
  State<IntroSliderScreen> createState() => _IntroSliderScreenState();
}

class _IntroSliderScreenState extends State<IntroSliderScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _slides = [
    _SlideData(
      icon: Icons.receipt_long_rounded,
      title: 'Know Your Bill Before It Arrives',
      subtitle: 'Enter your meter reading and see your estimated bill instantly.',
    ),
    _SlideData(
      icon: Icons.shield_rounded,
      title: 'Stay in the Protected Zone',
      subtitle: 'See exactly how many units you have left before your tariff increases.',
    ),
    _SlideData(
      icon: Icons.bar_chart_rounded,
      title: 'Track Every Month',
      subtitle: 'View your usage history and spot trends before they cost you.',
    ),
  ];

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.go(Routes.howManyMeters);
    }
  }

  void _skip() => context.go(Routes.howManyMeters);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _currentPage < _slides.length - 1
                    ? TextButton(
                        onPressed: _skip,
                        child: Text('Skip',
                            style: AppTextStyles.labelLarge.copyWith(color: AppColors.midGray)),
                      )
                    : const SizedBox(height: 40),
              ),
            ),
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) => _SlidePage(slide: _slides[i], isDark: isDark),
              ),
            ),
            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _currentPage ? AppColors.accent : AppColors.lightGray,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            AppSpacing.gapXl,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(
                    _currentPage == _slides.length - 1 ? 'Get Started' : 'Next',
                  ),
                ),
              ),
            ),
            AppSpacing.gapXxl,
          ],
        ),
      ),
    );
  }
}

class _SlideData {
  final IconData icon;
  final String title;
  final String subtitle;
  const _SlideData({required this.icon, required this.title, required this.subtitle});
}

class _SlidePage extends StatelessWidget {
  final _SlideData slide;
  final bool isDark;
  const _SlidePage({required this.slide, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              shape: BoxShape.circle,
            ),
            child: Icon(slide.icon, size: 64, color: AppColors.accent),
          ),
          AppSpacing.gapXxl,
          Text(
            slide.title,
            style: AppTextStyles.headlineLarge.copyWith(
              color: isDark ? AppColors.nearWhite : AppColors.nearBlack,
            ),
            textAlign: TextAlign.center,
          ),
          AppSpacing.gapLg,
          Text(
            slide.subtitle,
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.midGray),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
