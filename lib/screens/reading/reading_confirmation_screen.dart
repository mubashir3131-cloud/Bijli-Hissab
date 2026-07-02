// lib/screens/reading/reading_confirmation_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../models/reading_model.dart';
import '../../models/bill_model.dart';
import '../../logic/calculation_engine.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';
import '../../core/constants/app_constants.dart';
import '../../theme/app_theme.dart';

class ReadingConfirmationScreen extends ConsumerStatefulWidget {
  final String meterId;
  final double currentReading;
  final double? previousReading;
  final DateTime readingDate;
  final bool isMeterReplacement;

  const ReadingConfirmationScreen({
    super.key,
    required this.meterId,
    required this.currentReading,
    this.previousReading,
    required this.readingDate,
    this.isMeterReplacement = false,
  });

  @override
  ConsumerState<ReadingConfirmationScreen> createState() =>
      _ReadingConfirmationScreenState();
}

class _ReadingConfirmationScreenState
    extends ConsumerState<ReadingConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  double get _unitsConsumed {
    if (widget.previousReading == null || widget.isMeterReplacement) {
      return widget.currentReading;
    }
    return (widget.currentReading - widget.previousReading!)
        .clamp(0.0, double.infinity);
  }

  DateTime _cycleStartForReading(int startDay) {
    final safeStartDay = startDay.clamp(1, 28).toInt();
    final readingDate = widget.readingDate;
    if (readingDate.day >= safeStartDay) {
      return DateTime(readingDate.year, readingDate.month, safeStartDay);
    }
    final lastMonth = DateTime(readingDate.year, readingDate.month - 1, 1);
    return DateTime(lastMonth.year, lastMonth.month, safeStartDay);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final metersAsync = ref.read(metersProvider);
      final meter =
          metersAsync.value?.firstWhere((m) => m.id == widget.meterId);
      if (meter == null) throw Exception('Meter not found');

      final tariff =
          ref.read(tariffConfigProvider((meter.disco, meter.tariffCategory)));

      final cycleStart = _cycleStartForReading(meter.billingCycleStartDay);
      final cycleEnd = cycleStart.add(
        Duration(days: AppConstants.defaultBillingCycleDays),
      );

      // Save reading
      final reading = ReadingModel(
        id: '',
        meterId: widget.meterId,
        readingValue: widget.currentReading,
        readingDate: widget.readingDate,
        unitsConsumed: _unitsConsumed,
        isManualEntry: true,
        isMeterReplacement: widget.isMeterReplacement,
        createdAt: DateTime.now(),
      );
      final readingId =
          await ref.read(readingRepositoryProvider).addReading(reading);

      // Calculate and save bill
      final bill = calculateBill(
        unitsConsumed: _unitsConsumed,
        tariffCategory: meter.tariffCategory,
        slabs: tariff.slabs,
        fixedCharge: tariff.fixedCharge,
        gstPercent: AppConstants.defaultGstPercent,
      );

      final billModel = BillModel(
        id: '',
        meterId: widget.meterId,
        readingId: readingId,
        unitsConsumed: _unitsConsumed,
        energyCharge: bill.energyCharge,
        fixedCharge: bill.fixedCharge,
        fpaAmount: 0,
        qtaAmount: 0,
        gstAmount: bill.gstAmount,
        totalEstimatedBill: bill.totalEstimatedBill,
        billingCycleStart: cycleStart,
        billingCycleEnd: cycleEnd,
        tierAtTimeOfBill: meter.tariffCategory,
        discoAtTimeOfBill: meter.disco,
        createdAt: DateTime.now(),
        slabBreakdown: bill.slabItems.map((item) => item.toMap()).toList(),
      );
      await ref.read(billRepositoryProvider).saveBill(billModel);

      // Increment reading count for sign-in prompt
      final prefs = ref.read(sharedPreferencesProvider);
      final count =
          (prefs.getInt(AppConstants.prefReadingCountForPrompt) ?? 0) + 1;
      await prefs.setInt(AppConstants.prefReadingCountForPrompt, count);

      if (!mounted) return;
      context.go(Routes.home);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final metersValue = ref.watch(metersProvider).value;
    final meter = metersValue == null || metersValue.isEmpty
        ? null
        : metersValue.firstWhere(
            (m) => m.id == widget.meterId,
            orElse: () => metersValue.first,
          );

    if (meter == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tariff =
        ref.watch(tariffConfigProvider((meter.disco, meter.tariffCategory)));
    final bill = calculateBill(
      unitsConsumed: _unitsConsumed,
      tariffCategory: meter.tariffCategory,
      slabs: tariff.slabs,
      fixedCharge: tariff.fixedCharge,
      gstPercent: AppConstants.defaultGstPercent,
    );

    final remaining = calculateRemainingForTier(
      unitsUsedSoFar: _unitsConsumed,
      tariffCategory: meter.tariffCategory,
    );

    final cycleStart = _cycleStartForReading(meter.billingCycleStartDay);
    final daysElapsed = widget.readingDate
        .difference(cycleStart)
        .inDays
        .clamp(1, AppConstants.defaultBillingCycleDays)
        .toInt();
    final projection = computeProjection(
      unitsUsedSoFar: _unitsConsumed,
      daysElapsed: daysElapsed,
      totalCycleDays: AppConstants.defaultBillingCycleDays,
      tariffCategory: meter.tariffCategory,
      slabs: tariff.slabs,
      fixedCharge: tariff.fixedCharge,
      gstPercent: AppConstants.defaultGstPercent,
    );

    final sc = context.statusColors;
    final status = classifyStatus(
      unitsUsedSoFar: _unitsConsumed,
      tariffCategory: meter.tariffCategory,
      projectedEndUnits: projection.projectedEndUnits,
    );

    Color statusColor;
    switch (status) {
      case UsageStatus.green:
        statusColor = sc.green;
        break;
      case UsageStatus.orange:
        statusColor = sc.orange;
        break;
      case UsageStatus.red:
        statusColor = sc.red;
        break;
    }

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Reading Confirmed'),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          children: [
            AppSpacing.gapXl,
            // Animated check mark
            ScaleTransition(
              scale: _scaleAnim,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: sc.greenBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, size: 48, color: sc.green),
              ),
            ),
            AppSpacing.gapLg,
            Text('Reading Saved!',
                style: AppTextStyles.headlineMedium.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
            AppSpacing.gapXxl,

            // Units + Rs paired stat cards — ALWAYS together
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Units Consumed',
                    value: _unitsConsumed.toStringAsFixed(0),
                    unit: 'units',
                    isDark: isDark,
                  ),
                ),
                AppSpacing.gapHMd,
                Expanded(
                  child: _StatCard(
                    label: '≈ Cost This Cycle',
                    value: 'Rs ${bill.totalEstimatedBill.toStringAsFixed(0)}',
                    unit: 'estimated',
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            AppSpacing.gapLg,

            // Remaining units
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(
                    color:
                        isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 18, color: statusColor),
                      AppSpacing.gapHSm,
                      Expanded(
                        child: Text(
                          remaining.remainingForCurrentTier >= 0
                              ? '${remaining.remainingForCurrentTier.toStringAsFixed(0)} units remaining to stay ${remaining.currentTierLabel}'
                              : 'You have crossed into ${remaining.nextTierLabel} for this cycle',
                          style: AppTextStyles.titleMedium
                              .copyWith(color: statusColor),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  Text(
                    projection.projectedBill == null
                        ? 'At this pace, projection will appear after enough cycle data is available.'
                        : 'At ${projection.dailyAverage.toStringAsFixed(1)} units/day, your projected bill is ≈ Rs ${projection.projectedBill!.totalEstimatedBill.toStringAsFixed(0)} by cycle-end',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.midGray),
                  ),
                ],
              ),
            ),
            AppSpacing.gapXl,

            // Disclaimer
            Text(
              'This is an estimate. Your actual bill may differ due to FPA, taxes & DISCO charges.',
              style: AppTextStyles.disclaimer,
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapXxl,

            // Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation(AppColors.nearBlack)))
                    : const Text('Save Reading'),
              ),
            ),
            AppSpacing.gapMd,
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.pop(),
                child: const Text('Edit Reading'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, unit;
  final bool isDark;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.unit,
      required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
          AppSpacing.gapSm,
          Text(value,
              style:
                  AppTextStyles.statNumber.copyWith(color: AppColors.accent)),
          Text(unit,
              style:
                  AppTextStyles.labelSmall.copyWith(color: AppColors.midGray)),
        ],
      ),
    );
  }
}
