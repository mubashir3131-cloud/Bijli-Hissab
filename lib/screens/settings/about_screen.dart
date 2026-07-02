// lib/screens/settings/about_screen.dart

import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/app_constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _faqs = [
    _Faq(
      q: 'Why does my estimated bill differ from the actual bill?',
      a: 'Your actual bill includes FPA, QTA, taxes, and other DISCO charges that vary monthly and cannot be predicted exactly. This app gives you the best estimate based on slab rates alone.',
    ),
    _Faq(
      q: 'What is Protected vs Non-Protected?',
      a: 'If you use 200 units or fewer per month, you get subsidised Protected rates. Above 200 units, your entire bill switches to the Non-Protected commercial rate — which can be 2–3× higher for the same units.',
    ),
    _Faq(
      q: 'Can I track multiple meters?',
      a: 'Yes. Add a meter for each connection — home, shop, office, or rental — from the Manage Meters screen in Settings.',
    ),
    _Faq(
      q: 'What if I miss a month and skip entering a reading?',
      a: 'Just enter your next meter reading when available. The app will calculate units based on the gap between your last entered reading and this one, which may span more than one month.',
    ),
    _Faq(
      q: 'Is my data private?',
      a: 'Yes. Your data is stored in your own Firebase account, not shared with anyone. Anonymous guest data is tied to your device session; linking an account protects it permanently.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('About & Help'), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          // App identity
          Center(
            child: Column(
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: const BoxDecoration(color: AppColors.accentLight, shape: BoxShape.circle),
                  child: const Icon(Icons.bolt_rounded, size: 42, color: AppColors.accent),
                ),
                AppSpacing.gapMd,
                Text(AppConstants.appName,
                    style: AppTextStyles.headlineMedium.copyWith(
                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                Text('Version 1.0.0',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
                Text('Built for Pakistani electricity consumers',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
              ],
            ),
          ),
          AppSpacing.gapXxl,

          // How to read meter
          Text('How to Read Your Physical Meter',
              style: AppTextStyles.titleLarge.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          AppSpacing.gapSm,
          Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stylized meter display
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.nearBlack,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('1  2  3  4  5',
                        style: AppTextStyles.heroNumberSmall.copyWith(
                            color: AppColors.accent, letterSpacing: 4)),
                  ),
                ),
                AppSpacing.gapMd,
                _Step(1, 'Find the row of digits on your meter display.', isDark: isDark),
                _Step(2, 'Write down the 5–6 digit number shown (ignore any digits after a decimal point).', isDark: isDark),
                _Step(3, 'Enter this number exactly into the app.', isDark: isDark),
                AppSpacing.gapSm,
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Example: If your meter shows "12345.6", enter "12345" (ignore the .6).',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.nearBlack),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapXl,

          // FAQ
          Text('Frequently Asked Questions',
              style: AppTextStyles.titleLarge.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          AppSpacing.gapSm,
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              children: _faqs.map((f) => ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                iconColor: AppColors.accent,
                collapsedIconColor: AppColors.midGray,
                title: Text(f.q,
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(f.a,
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray)),
                  ),
                ],
              )).toList(),
            ),
          ),
          AppSpacing.gapXl,

          Center(
            child: Text('Data sourced from NEPRA public tariff notices.',
                style: AppTextStyles.disclaimer),
          ),
          AppSpacing.gapXl,
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final int number;
  final String text;
  final bool isDark;
  const _Step(this.number, this.text, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24, height: 24,
            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            child: Center(
              child: Text('$number',
                  style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.nearBlack, fontWeight: FontWeight.w700)),
            ),
          ),
          AppSpacing.gapHSm,
          Expanded(
            child: Text(text,
                style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          ),
        ],
      ),
    );
  }
}

class _Faq {
  final String q, a;
  const _Faq({required this.q, required this.a});
}
