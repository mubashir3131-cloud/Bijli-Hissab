// lib/screens/notifications/notifications_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/alert_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alertsAsync = ref.watch(alertsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Alerts'),
        backgroundColor: Colors.transparent,
        actions: [
          TextButton(
            onPressed: () => ref.read(alertRepositoryProvider).markAllRead(),
            child: Text('Mark All Read',
                style: AppTextStyles.labelMedium.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
      body: alertsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.accent))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (alerts) {
          if (alerts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.notifications_none_rounded,
                        size: 72, color: AppColors.midGray),
                    AppSpacing.gapXl,
                    Text('No alerts yet',
                        style: AppTextStyles.headlineSmall.copyWith(
                            color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                    AppSpacing.gapSm,
                    Text(
                      "You'll be notified before you cross into a higher tariff tier.",
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            itemCount: alerts.length,
            separatorBuilder: (_, __) => AppSpacing.gapSm,
            itemBuilder: (_, i) => _AlertCard(alert: alerts[i], isDark: isDark, ref: ref),
          );
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final AlertModel alert;
  final bool isDark;
  final WidgetRef ref;
  const _AlertCard({required this.alert, required this.isDark, required this.ref});

  _AlertAppearance _appearance() {
    switch (alert.alertType) {
      case 'tierCrossing':
        return _AlertAppearance(
          icon: Icons.warning_amber_rounded,
          iconColor: AppColors.accent,
          iconBg: AppColors.accentLight,
        );
      case 'highUsage':
        return _AlertAppearance(
          icon: Icons.trending_up_rounded,
          iconColor: const Color(0xFFC0392B),
          iconBg: const Color(0xFFFFECEC),
        );
      case 'monthlyReminder':
        return _AlertAppearance(
          icon: Icons.calendar_today_rounded,
          iconColor: AppColors.midGray,
          iconBg: AppColors.lightGray,
        );
      default:
        return _AlertAppearance(
          icon: Icons.info_outline_rounded,
          iconColor: AppColors.midGray,
          iconBg: AppColors.lightGray,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ap = _appearance();
    final isUnread = !alert.isRead;
    return Dismissible(
      key: Key(alert.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFD93025),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) async {
        await ref.read(alertRepositoryProvider).deleteAlert(alert.id);
      },
      child: GestureDetector(
        onTap: () => ref.read(alertRepositoryProvider).markRead(alert.id),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border(
              left: BorderSide(
                  color: isUnread ? AppColors.accent : Colors.transparent, width: 3),
              top: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              right: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              bottom: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: ap.iconBg, shape: BoxShape.circle),
                  child: Icon(ap.icon, color: ap.iconColor, size: 20),
                ),
                AppSpacing.gapHMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(alert.title,
                          style: AppTextStyles.titleMedium.copyWith(
                              color: isDark ? AppColors.nearWhite : AppColors.nearBlack,
                              fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400)),
                      AppSpacing.gapXs,
                      Text(alert.message,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
                      AppSpacing.gapXs,
                      Text(
                        '${alert.triggeredAt.day}/${alert.triggeredAt.month}/${alert.triggeredAt.year}',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.softGray),
                      ),
                    ],
                  ),
                ),
                if (isUnread)
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(
                        color: AppColors.accent, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertAppearance {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  const _AlertAppearance(
      {required this.icon, required this.iconColor, required this.iconBg});
}
