// lib/screens/onboarding/language_selection_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';
import '../../core/utils/simple_locale.dart';

class LanguageSelectionScreen extends ConsumerStatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  ConsumerState<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends ConsumerState<LanguageSelectionScreen> {
  String? _selected;
  bool _continuing = false;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(localeProvider).languageCode;
  }


  Future<void> _selectAndContinue(String lang) async {
    if (_continuing) return;
    setState(() {
      _selected = lang;
      _continuing = true;
    });
    await ref.read(localeProvider.notifier).setLocale(lang);
    if (!mounted) return;
    context.go(Routes.howManyMeters);
  }

  Future<void> _continue() async {
    final selected = _selected;
    if (selected == null || _continuing) return;
    setState(() => _continuing = true);
    await ref.read(localeProvider.notifier).setLocale(selected);
    if (!mounted) return;
    context.go(Routes.howManyMeters);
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
                onPressed: _selected != null && !_continuing ? _continue : null,
                child: _continuing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(AppColors.nearBlack),
                        ),
                      )
                    : Text(t(context, 'Continue to Meter Setup', 'میٹر سیٹ اپ پر جائیں')),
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.accentLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          size: 38,
                          color: AppColors.accent,
                        ),
                      ),
                      AppSpacing.gapXl,
                      Text(
                        t(context, 'Choose Language', 'زبان منتخب کریں'),
                        style: AppTextStyles.headlineLarge.copyWith(
                          color: isDark ? AppColors.nearWhite : AppColors.nearBlack,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.gapSm,
                      Text(
                        t(context, 'Select the language you want to use', 'اپنی پسند کی زبان منتخب کریں'),
                        style: AppTextStyles.urduHeadline.copyWith(color: AppColors.midGray),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.gapXxl,
                      _LangCard(
                        language: 'en',
                        title: 'English',
                        subtitle: 'Set up meter in English',
                        badge: 'EN',
                        isSelected: _selected == 'en',
                        onTap: () => _selectAndContinue('en'),
                        isDark: isDark,
                      ),
                      AppSpacing.gapLg,
                      _LangCard(
                        language: 'ur',
                        title: 'اردو',
                        subtitle: 'اردو میں میٹر سیٹ اپ کریں',
                        badge: 'UR',
                        isSelected: _selected == 'ur',
                        onTap: () => _selectAndContinue('ur'),
                        isDark: isDark,
                        titleStyle: AppTextStyles.urduDisplay,
                        subtitleStyle: AppTextStyles.urduBody,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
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

class _LangCard extends StatelessWidget {
  final String language;
  final String title;
  final String subtitle;
  final String badge;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  const _LangCard({
    required this.language,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
    this.titleStyle,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: title,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.accentDim : AppColors.accentLight)
                : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(
              color: isSelected ? AppColors.accent : (isDark ? AppColors.borderDark : AppColors.borderLight),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent : AppColors.paleGray,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  badge,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: isSelected ? AppColors.nearBlack : AppColors.darkGray,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              AppSpacing.gapHLg,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: (titleStyle ?? AppTextStyles.headlineSmall).copyWith(
                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack,
                      ),
                    ),
                    AppSpacing.gapXs,
                    Text(
                      subtitle,
                      style: (subtitleStyle ?? AppTextStyles.bodyMedium).copyWith(
                        color: AppColors.midGray,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapHMd,
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: isSelected
                    ? Container(
                        key: const ValueKey('selected'),
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, size: 16, color: AppColors.nearBlack),
                      )
                    : const SizedBox(
                        key: ValueKey('unselected'),
                        width: 24,
                        height: 24,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
