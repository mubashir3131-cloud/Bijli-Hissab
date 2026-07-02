// lib/screens/settings/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);
    final isAnon = ref.watch(isAnonymousProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Settings'), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          // ── Preferences ──────────────────────────────────────────────────
          _SectionLabel('Preferences', isDark: isDark),

          // Theme
          _SettingsCard(isDark: isDark, child: Column(children: [
            _Row(
              icon: Icons.palette_outlined,
              label: 'Theme',
              isDark: isDark,
              trailing: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                ],
                selected: {themeMode},
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.selected) ? AppColors.nearBlack : AppColors.midGray,
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.selected) ? AppColors.accent : Colors.transparent,
                  ),
                ),
                onSelectionChanged: (s) =>
                    ref.read(themeProvider.notifier).setTheme(s.first),
              ),
            ),
          ])),
          AppSpacing.gapSm,

          // Language
          _SettingsCard(isDark: isDark, child: _Row(
            icon: Icons.language_rounded,
            label: 'Language',
            isDark: isDark,
            subtitle: locale.languageCode == 'ur' ? 'اردو' : 'English',
            onTap: () => _showLanguageSheet(context, ref),
          )),
          AppSpacing.gapXl,

          // ── Account ───────────────────────────────────────────────────────
          _SectionLabel('Account', isDark: isDark),
          _SettingsCard(isDark: isDark, child: _Row(
            icon: isAnon ? Icons.person_outline_rounded : Icons.check_circle_outlined,
            iconColor: isAnon ? AppColors.accent : const Color(0xFF1E7E3A),
            label: isAnon ? 'Guest Account' : (user?.email ?? 'Linked Account'),
            subtitle: isAnon ? 'Sign in to protect your data' : 'Your data is protected',
            isDark: isDark,
            onTap: () => context.push(Routes.account),
          )),
          AppSpacing.gapXl,

          // ── Meters ────────────────────────────────────────────────────────
          _SectionLabel('Meters', isDark: isDark),
          _SettingsCard(isDark: isDark, child: _Row(
            icon: Icons.electric_meter_outlined,
            label: 'Manage Meters',
            isDark: isDark,
            onTap: () => context.push(Routes.manageMeters),
          )),
          AppSpacing.gapXl,

          // ── Information ───────────────────────────────────────────────────
          _SectionLabel('Information', isDark: isDark),
          _SettingsCard(isDark: isDark, child: Column(children: [
            _Row(
              icon: Icons.info_outline_rounded,
              label: 'Tariff Information',
              isDark: isDark,
              onTap: () => context.push(Routes.tariffInfo),
            ),
            Divider(height: 1, color: isDark ? AppColors.borderDark : AppColors.borderLight),
            _Row(
              icon: Icons.help_outline_rounded,
              label: 'About & Help',
              isDark: isDark,
              onTap: () => context.push(Routes.about),
            ),
          ])),
          AppSpacing.gapXl,

          // ── Data ─────────────────────────────────────────────────────────
          _SectionLabel('Data', isDark: isDark),
          _SettingsCard(isDark: isDark, child: Column(children: [
            _Row(
              icon: Icons.file_download_outlined,
              label: 'Export Data',
              isDark: isDark,
              onTap: () => context.push(Routes.exportData),
            ),
            Divider(height: 1, color: isDark ? AppColors.borderDark : AppColors.borderLight),
            _Row(
              icon: Icons.privacy_tip_outlined,
              label: 'Data & Privacy',
              isDark: isDark,
              onTap: () => context.push(Routes.dataPrivacy),
            ),
          ])),

          AppSpacing.gapXxl,
          // App version
          Center(
            child: Text('Bijli Hisab v1.0.0 — Built for Pakistan',
                style: AppTextStyles.disclaimer),
          ),
          AppSpacing.gapXl,
        ],
      ),
    );
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const _LangBadge('EN'),
              title: const Text('English'),
              onTap: () {
                ref.read(localeProvider.notifier).setLocale('en');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const _LangBadge('UR'),
              title: const Text('اردو', style: AppTextStyles.urduBody),
              onTap: () {
                ref.read(localeProvider.notifier).setLocale('ur');
                Navigator.pop(ctx);
              },
            ),
            AppSpacing.gapLg,
          ],
        ),
      ),
    );
  }
}


class _LangBadge extends StatelessWidget {
  const _LangBadge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: AppTextStyles.labelMedium.copyWith(
          color: AppColors.nearBlack,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;
  const _SectionLabel(this.text, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(text.toUpperCase(),
          style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray, letterSpacing: 1.2)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _SettingsCard({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: child,
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool isDark;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;
  const _Row({
    required this.icon,
    required this.label,
    required this.isDark,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 20, color: iconColor ?? AppColors.accent),
            ),
            AppSpacing.gapHMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppTextStyles.titleMedium.copyWith(
                          color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
                ],
              ),
            ),
            trailing ??
                (onTap != null
                    ? const Icon(Icons.chevron_right_rounded, color: AppColors.midGray)
                    : const SizedBox()),
          ],
        ),
      ),
    );
  }
}
