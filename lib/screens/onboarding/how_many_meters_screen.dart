// lib/screens/onboarding/how_many_meters_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';
import '../../core/utils/simple_locale.dart';

class HowManyMetersScreen extends StatefulWidget {
  const HowManyMetersScreen({super.key});

  @override
  State<HowManyMetersScreen> createState() => _HowManyMetersScreenState();
}

class _HowManyMetersScreenState extends State<HowManyMetersScreen> {
  int? _selected;

  static const _options = [
    _MeterOption(count: 1, icon: Icons.home_rounded),
    _MeterOption(count: 2, icon: Icons.store_rounded),
    _MeterOption(count: 3, icon: Icons.grid_view_rounded),
  ];

  void _continue() {
    if (_selected == null) return;
    context.go(Routes.addMeterSetup, extra: {'isSetup': true});
  }

  String _meterLabel(BuildContext context, int count) {
    switch (count) {
      case 1:
        return t(context, '1 Meter', '۱ میٹر');
      case 2:
        return t(context, '2 Meters', '۲ میٹر');
      default:
        return t(context, '3 or More', '۳ یا زیادہ');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.sm,
          AppSpacing.pagePadding,
          AppSpacing.lg,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected != null ? _continue : null,
                child: Text(t(context, 'Continue', 'آگے بڑھیں')),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 760,
                    minHeight: constraints.maxHeight > 96 ? constraints.maxHeight - 96 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        t(context, 'How many meters\ndo you have?', 'آپ کے کتنے میٹر ہیں؟'),
                        style: AppTextStyles.headlineLarge.copyWith(
                          color: isDark ? AppColors.nearWhite : AppColors.nearBlack,
                        ),
                      ),
                      AppSpacing.gapSm,
                      Text(
                        t(context, 'You can add more later.', 'آپ بعد میں مزید میٹر شامل کر سکتے ہیں۔'),
                        style: AppTextStyles.bodyLarge.copyWith(color: AppColors.midGray),
                      ),
                      AppSpacing.gapXxl,
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => context.push(Routes.testMeter),
                          icon: const Icon(Icons.science_rounded),
                          label: Text(t(context, 'Test previous bill first', 'پہلے پچھلا بل ٹیسٹ کریں')),
                        ),
                      ),
                      ...List.generate(_options.length, (i) {
                        final opt = _options[i];
                        final sel = _selected == opt.count;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                            onTap: () {
                              setState(() => _selected = opt.count);
                              _continue();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
                              decoration: BoxDecoration(
                                color: sel
                                    ? (isDark ? AppColors.accentDim : AppColors.accentLight)
                                    : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                                border: Border.all(
                                  color: sel
                                      ? AppColors.accent
                                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                                  width: sel ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: sel ? AppColors.accent : AppColors.lightGray,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      opt.icon,
                                      color: sel ? AppColors.nearBlack : AppColors.midGray,
                                      size: 26,
                                    ),
                                  ),
                                  AppSpacing.gapHLg,
                                  Expanded(
                                    child: Text(
                                      _meterLabel(context, opt.count),
                                      style: AppTextStyles.titleLarge.copyWith(
                                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack,
                                      ),
                                    ),
                                  ),
                                  if (sel)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.accent,
                                      size: 24,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MeterOption {
  final int count;
  final IconData icon;
  const _MeterOption({required this.count, required this.icon});
}
