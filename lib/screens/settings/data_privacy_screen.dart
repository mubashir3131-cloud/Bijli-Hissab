// lib/screens/settings/data_privacy_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';

class DataPrivacyScreen extends ConsumerWidget {
  const DataPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Data & Privacy'), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          _InfoSection(
            icon: Icons.storage_rounded,
            title: 'What We Store',
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BulletPoint('✓ Meter names and configuration', color: const Color(0xFF1E7E3A)),
                _BulletPoint('✓ Meter readings you enter', color: const Color(0xFF1E7E3A)),
                _BulletPoint('✓ Calculated bill estimates', color: const Color(0xFF1E7E3A)),
                _BulletPoint('✓ App preferences (theme, language)', color: const Color(0xFF1E7E3A)),
                AppSpacing.gapSm,
                _BulletPoint('✗ Your actual electricity bills', color: AppColors.midGray),
                _BulletPoint('✗ Payment information of any kind', color: AppColors.midGray),
                _BulletPoint('✗ Your contact details (without sign-in)', color: AppColors.midGray),
              ],
            ),
          ),
          AppSpacing.gapMd,

          _InfoSection(
            icon: Icons.cloud_rounded,
            title: 'Where Your Data Lives',
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your data is stored in Google Firebase Firestore under your unique user ID. Only you can access your data — nobody else, including us.',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray),
                ),
                AppSpacing.gapSm,
                Text(
                  'Guest users: data is tied to your anonymous Firebase session. If you clear app data or reinstall, this data may be lost. Sign in to protect it permanently.',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray),
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,

          // Delete account card (red-tinted)
          Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: const Color(0xFFFFECEC),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: const Color(0xFFC0392B).withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFC0392B), size: 22),
                    AppSpacing.gapHSm,
                    Text('Delete My Account',
                        style: AppTextStyles.titleLarge.copyWith(color: const Color(0xFFC0392B))),
                  ],
                ),
                AppSpacing.gapSm,
                Text(
                  'This will permanently delete your account and ALL your meter readings, history, and settings from our servers. This cannot be undone.',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.darkGray),
                ),
                AppSpacing.gapMd,
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmDelete(context, ref),
                    icon: const Icon(Icons.delete_forever_rounded,
                        color: Color(0xFFC0392B), size: 18),
                    label: const Text('Delete My Account & Data',
                        style: TextStyle(color: Color(0xFFC0392B))),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFC0392B)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapXl,

          Center(
            child: TextButton(
              onPressed: () {},
              child: Text('Privacy Policy',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.accent)),
            ),
          ),
          AppSpacing.gapXl,
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Are You Sure?'),
        content: const Text(
          'This will permanently delete your account and ALL your data from our servers. This action CANNOT be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC0392B)),
            child: const Text('Delete Everything'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmed) return;
    await ref.read(authRepositoryProvider).deleteAccount();
    if (!context.mounted) return;
    context.go(Routes.splash);
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final bool isDark;
  const _InfoSection(
      {required this.icon, required this.title, required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: const BoxDecoration(color: AppColors.accentLight, shape: BoxShape.circle),
                child: Icon(icon, color: AppColors.accent, size: 20),
              ),
              AppSpacing.gapHMd,
              Text(title,
                  style: AppTextStyles.titleLarge.copyWith(
                      color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
            ],
          ),
          AppSpacing.gapMd,
          child,
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  final Color color;
  const _BulletPoint(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: AppTextStyles.bodyMedium.copyWith(color: color)),
    );
  }
}
