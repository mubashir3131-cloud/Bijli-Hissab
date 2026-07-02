// lib/screens/home/home_dashboard_screen.dart
// THE HERO SCREEN — Remaining Units Gauge + Live Rs Cost, always paired

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../providers/providers.dart';
import '../../models/meter_model.dart';
import '../../logic/calculation_engine.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../core/constants/route_names.dart';
import '../../core/extensions/datetime_extensions.dart';
import '../../core/utils/simple_locale.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metersAsync = ref.watch(metersProvider);
    final selectedMeter = ref.watch(selectedMeterProvider);
    final unreadCount = ref.watch(unreadAlertCountProvider).value ?? 0;
    final showSignIn = ref.watch(showSignInPromptProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: _buildAppBar(context, ref, selectedMeter, unreadCount, isDark),
      body: metersAsync.when(
        loading: () => const _LoadingShimmer(),
        error: (e, _) => _DashboardErrorState(
          error: e,
          isDark: isDark,
          onRetry: () => ref.invalidate(metersProvider),
        ),
        data: (meters) {
          if (meters.isEmpty) {
            return _NoMetersState(
              onAdd: () => context.go(
                Routes.addMeterSetup,
                extra: {'isSetup': false},
              ),
            );
          }
          final meter = selectedMeter ?? meters.first;
          return _DashboardBody(
              meter: meter, allMeters: meters, showSignIn: showSignIn);
        },
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, WidgetRef ref, MeterModel? meter,
      int unreadCount, bool isDark) {
    final meters = ref.watch(metersProvider).value ?? [];
    return AppBar(
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
              color: AppColors.accentLight, shape: BoxShape.circle),
          child:
              const Icon(Icons.bolt_rounded, size: 22, color: AppColors.accent),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bijli Hisab',
              style: AppTextStyles.titleLarge.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          if (meter != null)
            Text(meter.name,
                style:
                    AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
        ],
      ),
      actions: [
        // Meter switcher (if multiple)
        if (meters.length > 1)
          PopupMenuButton<String>(
            icon: const Icon(Icons.swap_horiz_rounded),
            onSelected: (id) =>
                ref.read(selectedMeterIdProvider.notifier).state = id,
            itemBuilder: (_) => meters
                .map((m) => PopupMenuItem(value: m.id, child: Text(m.name)))
                .toList(),
          ),
        // Notifications
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => context.push(Routes.notifications),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                      color: AppColors.accent, shape: BoxShape.circle),
                  child: Text('$unreadCount',
                      style: AppTextStyles.labelSmall
                          .copyWith(fontSize: 9, color: AppColors.nearBlack),
                      textAlign: TextAlign.center),
                ),
              ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.push(Routes.settings),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}


class _DashboardErrorState extends StatelessWidget {
  final Object error;
  final bool isDark;
  final VoidCallback onRetry;

  const _DashboardErrorState({
    required this.error,
    required this.isDark,
    required this.onRetry,
  });

  bool get _isConnectivityError {
    final e = error;
    if (e is FirebaseException) {
      return e.code == 'unavailable' ||
          e.code == 'network-request-failed' ||
          e.code == 'deadline-exceeded';
    }
    final msg = e.toString().toLowerCase();
    return msg.contains('network') ||
        msg.contains('internet') ||
        msg.contains('unavailable') ||
        msg.contains('offline');
  }

  @override
  Widget build(BuildContext context) {
    final title = _isConnectivityError
        ? t(context, 'No internet connection', 'انٹرنیٹ کنکشن نہیں ہے')
        : t(context, 'Something went wrong', 'کچھ غلط ہو گیا');
    final description = _isConnectivityError
        ? t(
            context,
            'Bijli Hisab needs connectivity to load or sync saved meter data. Check your connection and try again.',
            'محفوظ شدہ میٹر ڈیٹا load یا sync کرنے کے لیے Bijli Hisab کو internet چاہیے۔ اپنا connection check کر کے دوبارہ کوشش کریں۔',
          )
        : t(
            context,
            'The dashboard could not load right now. Please try again.',
            'Dashboard ابھی load نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
          );

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Icon(
                _isConnectivityError
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                color: _isConnectivityError
                    ? AppColors.statusOrangeLight
                    : AppColors.statusRedLight,
                size: 42,
              ),
            ),
            AppSpacing.gapLg,
            Text(
              title,
              style: AppTextStyles.titleLarge.copyWith(
                color: isDark ? AppColors.nearWhite : AppColors.nearBlack,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapSm,
            Text(
              description,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapLg,
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(t(context, 'Retry', 'دوبارہ کوشش')),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  final MeterModel meter;
  final List<MeterModel> allMeters;
  final bool showSignIn;

  const _DashboardBody(
      {required this.meter, required this.allMeters, required this.showSignIn});

  void _showProtectionAdvice(BuildContext context, DashboardState state, MeterModel meter) {
    final daysElapsed = state.totalCycleDays - state.daysRemaining;
    final daysLeft = state.daysRemaining <= 0 ? 1 : state.daysRemaining;
    final unitBudget = meter.tariffCategory == 'non_protected' ? 200.0 : 200.0;
    final remainingBudget = (unitBudget - state.unitsUsedSoFar).clamp(0.0, unitBudget);
    final dailyAllowed = remainingBudget / daysLeft;
    final isFastUse = daysElapsed <= 15 && state.unitsUsedSoFar >= 150;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t(context, 'Protected Usage Plan', 'پروٹیکٹڈ استعمال پلان')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meter.tariffCategory == 'non_protected'
                  ? t(context, 'You are marked Non-Protected. Keep monthly usage near or below 200 units and confirm the official category rule from your DISCO bill.', 'آپ نان پروٹیکٹڈ ہیں۔ ماہانہ استعمال تقریباً 200 یونٹ یا کم رکھنے کی کوشش کریں اور اپنے DISCO بل سے official category rule ضرور چیک کریں۔')
                  : isFastUse
                      ? t(context, 'Warning: you crossed about 150 units in the first 15 days. Reduce daily usage now to stay near 200 units.', 'خبردار: آپ پہلے 15 دنوں میں تقریباً 150 یونٹ کراس کر چکے ہیں۔ 200 یونٹ کے قریب رہنے کے لیے روزانہ استعمال کم کریں۔')
                      : t(context, 'You are still tracking your protected usage. Follow the daily unit target below.', 'آپ ابھی protected usage track کر رہے ہیں۔ نیچے دیا گیا daily target follow کریں۔'),
            ),
            AppSpacing.gapMd,
            Text('${t(context, 'Daily target from today', 'آج سے روزانہ ہدف')}: ${dailyAllowed.toStringAsFixed(1)} ${t(context, 'units/day', 'یونٹ/دن')}', style: AppTextStyles.titleMedium.copyWith(color: AppColors.accent)),
            AppSpacing.gapMd,
            Text(t(context, 'Practical tips: limit AC/heater hours, use fans where possible, avoid unnecessary water motor runs, and check high-watt appliances in the calculator.', 'عملی ٹپس: AC/heater کے گھنٹے کم کریں، جہاں ممکن ہو پنکھا استعمال کریں، water motor غیر ضروری نہ چلائیں، اور calculator میں زیادہ واٹ والی چیزیں چیک کریں۔')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t(context, 'OK', 'ٹھیک ہے'))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push(Routes.applianceCalculator, extra: meter.id);
            },
            child: Text(t(context, 'Open Calculator', 'کیلکولیٹر کھولیں')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardStateProvider(meter.id));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: () async => ref.invalidate(readingsProvider(meter.id)),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sign-in prompt
            if (showSignIn) ...[
              _SignInPromptBanner(ref: ref),
              AppSpacing.gapLg,
            ],

            // ── HERO SECTION ────────────────────────────────────────────────
            dashAsync == null
                ? _NoReadingCard(meterId: meter.id)
                : _HeroCard(state: dashAsync, meter: meter, isDark: isDark),

            AppSpacing.gapLg,

            // ── ADD READING + PROTECTED ADVICE ───────────────────────────────
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.push(Routes.addReading, extra: meter.id),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(t(context, 'Add Reading', 'ریڈنگ شامل کریں')),
                  ),
                ),
                AppSpacing.gapHMd,
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: dashAsync == null ? null : () => _showProtectionAdvice(context, dashAsync, meter),
                    icon: const Icon(Icons.tips_and_updates_rounded),
                    label: Text(t(context, 'Protected Tips', 'پروٹیکٹڈ ٹپس')),
                  ),
                ),
              ],
            ),

            if (dashAsync != null) ...[
              AppSpacing.gapLg,
              _ProtectionSuggestionCard(state: dashAsync, meter: meter, isDark: isDark),
            ],

            AppSpacing.gapLg,

            // ── QUICK ACTIONS ────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                    child: _QuickAction(
                  icon: Icons.history_rounded,
                  label: 'History',
                  onTap: () =>
                      context.push(Routes.historyList, extra: meter.id),
                )),
                AppSpacing.gapHMd,
                Expanded(
                    child: _QuickAction(
                  icon: Icons.receipt_long_rounded,
                  label: 'Bill',
                  onTap: () => context.push('/meter/${meter.id}/bill',
                      extra: <String, dynamic>{}),
                )),
                AppSpacing.gapHMd,
                Expanded(
                    child: _QuickAction(
                  icon: Icons.electrical_services_rounded,
                  label: 'Appliances',
                  onTap: () =>
                      context.push(Routes.applianceCalculator, extra: meter.id),
                )),
              ],
            ),

            // ── OTHER METERS (compact) ───────────────────────────────────────
            if (allMeters.length > 1) ...[
              AppSpacing.gapXl,
              Text('Other Meters',
                  style: AppTextStyles.titleMedium.copyWith(
                      color:
                          isDark ? AppColors.nearWhite : AppColors.nearBlack)),
              AppSpacing.gapSm,
              ...allMeters.where((m) => m.id != meter.id).map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _CompactMeterCard(meter: m, isDark: isDark),
                    ),
                  ),
            ],

            // ── DISCLAIMER ───────────────────────────────────────────────────
            AppSpacing.gapXl,
            Text(
              'Estimates only. Actual bill may differ due to FPA, taxes & DISCO charges.',
              style: AppTextStyles.disclaimer,
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapXl,
          ],
        ),
      ),
    );
  }
}


class _ProtectionSuggestionCard extends StatelessWidget {
  const _ProtectionSuggestionCard({required this.state, required this.meter, required this.isDark});

  final DashboardState state;
  final MeterModel meter;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final daysElapsed = state.totalCycleDays - state.daysRemaining;
    final isNonProtected = meter.tariffCategory == 'non_protected';
    final urgent = !isNonProtected && daysElapsed <= 15 && state.unitsUsedSoFar >= 150;
    final remainingDays = state.daysRemaining <= 0 ? 1 : state.daysRemaining;
    final remainingUnits = (200 - state.unitsUsedSoFar).clamp(0.0, 200.0);
    final dailyTarget = remainingUnits / remainingDays;
    final color = urgent || isNonProtected ? AppColors.statusOrangeLight : AppColors.statusGreenLight;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.energy_savings_leaf_rounded, color: color),
          AppSpacing.gapHSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isNonProtected
                      ? t(context, 'Non-Protected recovery plan', 'نان پروٹیکٹڈ سے واپسی پلان')
                      : urgent
                          ? t(context, 'High use early in cycle', 'سائیکل کے شروع میں زیادہ استعمال')
                          : t(context, 'Protected usage suggestion', 'پروٹیکٹڈ استعمال مشورہ'),
                  style: AppTextStyles.titleMedium.copyWith(color: isDark ? AppColors.nearWhite : AppColors.nearBlack),
                ),
                AppSpacing.gapXs,
                Text(
                  isNonProtected
                      ? t(context, 'Target around 6–7 units/day and keep monthly units near 200. Verify category rules from your DISCO bill.', 'روزانہ تقریباً 6–7 یونٹ کا ہدف رکھیں اور ماہانہ استعمال 200 کے قریب رکھیں۔ category rules اپنے DISCO bill سے verify کریں۔')
                      : t(context, 'To stay near 200 units, use about ${dailyTarget.toStringAsFixed(1)} units/day for the remaining days.', '200 یونٹ کے قریب رہنے کے لیے باقی دنوں میں تقریباً ${dailyTarget.toStringAsFixed(1)} یونٹ روزانہ استعمال کریں۔'),
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero Card ─────────────────────────────────────────────────────────────────
class _HeroCard extends StatelessWidget {
  final DashboardState state;
  final MeterModel meter;
  final bool isDark;

  const _HeroCard(
      {required this.state, required this.meter, required this.isDark});

  Color _gaugeColor(BuildContext context) {
    final sc = context.statusColors;
    switch (state.status) {
      case UsageStatus.green:
        return sc.green;
      case UsageStatus.orange:
        return sc.orange;
      case UsageStatus.red:
        return sc.red;
    }
  }

  String _statusLabel() {
    switch (state.status) {
      case UsageStatus.green:
        return 'On Track';
      case UsageStatus.orange:
        return 'Approaching Limit';
      case UsageStatus.red:
        return 'Limit Exceeded';
    }
  }

  @override
  Widget build(BuildContext context) {
    final gaugeColor = _gaugeColor(context);
    final rem = state.remaining;
    final proj = state.projection;
    final live = state.liveCostSoFar;
    final percent = rem.percentUsedInTier.clamp(0.0, 1.0);

    final remainingUnits = rem.remainingForCurrentTier;
    final isExceeded = remainingUnits < 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        boxShadow: AppSpacing.shadowMd,
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status pill
          _StatusPill(status: state.status, label: _statusLabel()),
          AppSpacing.gapLg,

          // Gauge + stats row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular gauge
              CircularPercentIndicator(
                radius: 80,
                lineWidth: 11,
                percent: percent,
                progressColor: gaugeColor,
                backgroundColor:
                    isDark ? AppColors.charcoal : AppColors.lightGray,
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 1200,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isExceeded ? '!' : remainingUnits.toStringAsFixed(0),
                      style: AppTextStyles.heroNumberSmall.copyWith(
                        color: isExceeded
                            ? const Color(0xFFC0392B)
                            : AppColors.accent,
                        fontSize: isExceeded ? 42 : 36,
                      ),
                    ),
                    Text('units',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.midGray)),
                    Text('left',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.midGray)),
                  ],
                ),
              ),
              AppSpacing.gapHXl,

              // Stats column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tier label
                    if (!isExceeded)
                      Text(
                        'to stay ${rem.currentTierLabel}',
                        style: AppTextStyles.labelMedium
                            .copyWith(color: AppColors.midGray),
                      )
                    else
                      Text(
                        'Now ${rem.nextTierLabel}',
                        style: AppTextStyles.labelMedium
                            .copyWith(color: const Color(0xFFC0392B)),
                      ),
                    AppSpacing.gapLg,

                    // Units used — ALWAYS with Rs
                    Text(
                      '${state.unitsUsedSoFar.toStringAsFixed(0)} units',
                      style: AppTextStyles.statNumber
                          .copyWith(color: AppColors.accent),
                    ),
                    Text(
                      '≈ ${live.totalEstimatedBill.toPkrString()} so far',
                      style: AppTextStyles.titleMedium.copyWith(
                          color: isDark
                              ? AppColors.nearWhite
                              : AppColors.nearBlack),
                    ),
                    AppSpacing.gapMd,

                    // Projection
                    Text(
                      'At ${proj.dailyAverage.toStringAsFixed(1)} units/day',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.midGray),
                    ),
                    Text(
                      '→ ~${proj.projectedEndUnits.toStringAsFixed(0)} units by end',
                      style: AppTextStyles.bodySmall.copyWith(
                          color: proj.willCrossTier
                              ? const Color(0xFFC0392B)
                              : AppColors.midGray),
                    ),
                    if (proj.projectedBill != null)
                      Text(
                        '≈ ${proj.projectedBill!.totalEstimatedBill.toPkrString()} projected',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.accent),
                      ),
                  ],
                ),
              ),
            ],
          ),

          AppSpacing.gapLg,
          // Cycle progress bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Day ${state.totalCycleDays - state.daysRemaining} of ${state.totalCycleDays}',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.midGray),
              ),
              Text(
                '${state.daysRemaining} days left',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.midGray),
              ),
            ],
          ),
          AppSpacing.gapSm,
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: state.percentOfCycleElapsed.clamp(0.0, 1.0),
              minHeight: 6,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              backgroundColor:
                  isDark ? AppColors.charcoal : AppColors.lightGray,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final UsageStatus status;
  final String label;
  const _StatusPill({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final sc = context.statusColors;
    Color bg, fg;
    switch (status) {
      case UsageStatus.green:
        bg = sc.greenBg;
        fg = sc.green;
        break;
      case UsageStatus.orange:
        bg = sc.orangeBg;
        fg = sc.orange;
        break;
      case UsageStatus.red:
        bg = sc.redBg;
        fg = sc.red;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          AppSpacing.gapHSm,
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: fg)),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.accent, size: 22),
            AppSpacing.gapXs,
            Text(label,
                style: AppTextStyles.labelSmall.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          ],
        ),
      ),
    );
  }
}

class _CompactMeterCard extends ConsumerWidget {
  final MeterModel meter;
  final bool isDark;
  const _CompactMeterCard({required this.meter, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(selectedMeterIdProvider.notifier).state = meter.id;
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            AppSpacing.gapHMd,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meter.name,
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                Text('${meter.disco} · ${meter.tariffCategory}',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.midGray)),
              ],
            ),
            const Spacer(),
            IconButton(
              tooltip: t(context, 'Delete meter', 'میٹر حذف کریں'),
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.statusRedLight),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(t(context, 'Delete meter?', 'میٹر حذف کریں؟')),
                    content: Text(t(context, 'This will remove this meter and its local readings in demo mode.', 'اس سے یہ میٹر اور demo mode کی readings حذف ہو جائیں گی۔')),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t(context, 'Cancel', 'منسوخ'))),
                      ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t(context, 'Delete', 'حذف کریں'))),
                    ],
                  ),
                ) ?? false;
                if (!confirm) return;
                await ref.read(meterRepositoryProvider).deleteMeter(meter.id);
                ref.invalidate(metersProvider);
              },
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.midGray),
          ],
        ),
      ),
    );
  }
}

class _NoReadingCard extends StatelessWidget {
  final String meterId;
  const _NoReadingCard({required this.meterId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        children: [
          const Icon(Icons.electric_meter_outlined,
              size: 56, color: AppColors.accent),
          AppSpacing.gapLg,
          Text('No reading yet this cycle',
              style: AppTextStyles.headlineSmall.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          AppSpacing.gapSm,
          Text('Add your first reading to see your bill estimate.',
              style:
                  AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _NoMetersState extends StatelessWidget {
  final VoidCallback onAdd;
  const _NoMetersState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.electric_meter_outlined,
                size: 80, color: AppColors.accent),
            AppSpacing.gapXl,
            Text('No meters added yet',
                style: AppTextStyles.headlineMedium.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
            AppSpacing.gapSm,
            Text('Add your electricity meter to get started.',
                style:
                    AppTextStyles.bodyLarge.copyWith(color: AppColors.midGray),
                textAlign: TextAlign.center),
            AppSpacing.gapXl,
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add My Meter'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation(AppColors.accent),
      ),
    );
  }
}

class _SignInPromptBanner extends StatelessWidget {
  final WidgetRef ref;
  const _SignInPromptBanner({required this.ref});

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(totalReadingCountProvider);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded,
              color: AppColors.accent, size: 22),
          AppSpacing.gapHMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Protect Your Data',
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.nearBlack)),
                Text('$count readings saved. Sign in to keep them safe.',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.darkGray)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push(Routes.account),
            child: const Text('Save'),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppColors.midGray),
            onPressed: () async {
              await ref
                  .read(sharedPreferencesProvider)
                  .setBool('signin_prompt_shown', true);
            },
          ),
        ],
      ),
    );
  }
}
