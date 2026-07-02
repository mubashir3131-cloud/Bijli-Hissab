// lib/screens/meter/bill_breakdown_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../logic/calculation_engine.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/app_constants.dart';

class BillBreakdownScreen extends ConsumerStatefulWidget {
  final String meterId;
  final String? billId;
  const BillBreakdownScreen({super.key, required this.meterId, this.billId});

  @override
  ConsumerState<BillBreakdownScreen> createState() => _BillBreakdownScreenState();
}

class _BillBreakdownScreenState extends ConsumerState<BillBreakdownScreen> {
  double _fpa = 0;
  double _qta = 0;
  final _fpaCtrl = TextEditingController();
  final _qtaCtrl = TextEditingController();

  @override
  void dispose() {
    _fpaCtrl.dispose();
    _qtaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final metersAsync = ref.watch(metersProvider);
    final meters = metersAsync.value;
    final meter = meters == null || meters.isEmpty
        ? null
        : meters.firstWhere(
            (m) => m.id == widget.meterId,
            orElse: () => meters.first,
          );
    final dashState = ref.watch(dashboardStateProvider(widget.meterId));

    if (meter == null || dashState == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bill Breakdown')),
        body: const Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.accent))),
      );
    }

    final tariff = ref.watch(tariffConfigProvider((meter.disco, meter.tariffCategory)));
    final bill = calculateBill(
      unitsConsumed: dashState.unitsUsedSoFar,
      tariffCategory: meter.tariffCategory,
      slabs: tariff.slabs,
      fixedCharge: tariff.fixedCharge,
      fpaAmount: _fpa,
      qtaAmount: _qta,
      gstPercent: AppConstants.defaultGstPercent,
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Bill Breakdown'), backgroundColor: Colors.transparent),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Text('Estimated Total',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.darkGray)),
                  AppSpacing.gapSm,
                  Text('Rs ${bill.totalEstimatedBill.toStringAsFixed(0)}',
                      style: AppTextStyles.heroNumberSmall.copyWith(color: AppColors.accent)),
                  Text('for ${dashState.unitsUsedSoFar.toStringAsFixed(0)} units',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.darkGray)),
                ],
              ),
            ),
            AppSpacing.gapXl,

            // Energy Charge
            _SectionHeader('Energy Charge Breakdown', isDark: isDark),
            AppSpacing.gapSm,
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                children: [
                  ...bill.slabItems.asMap().entries.map((e) {
                    final item = e.value;
                    final isLast = e.key == bill.slabItems.length - 1;
                    return _SlabRow(item: item, isLast: isLast, isDark: isDark);
                  }),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Energy Charge',
                            style: AppTextStyles.titleMedium.copyWith(
                                color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                        Text('Rs ${bill.energyCharge.toStringAsFixed(0)}',
                            style: AppTextStyles.titleMedium.copyWith(color: AppColors.accent)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapXl,

            // Other Charges
            _SectionHeader('Other Charges', isDark: isDark),
            AppSpacing.gapSm,
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                children: [
                  _ChargeRow('Fixed Monthly Charge', bill.fixedCharge, isDark: isDark),
                  _ChargeRow('GST (${AppConstants.defaultGstPercent.toStringAsFixed(0)}%)',
                      bill.gstAmount, isDark: isDark),
                  _ChargeRow('FPA (Fuel Price Adjustment)', _fpa,
                      isDark: isDark, isOptional: true),
                  _ChargeRow('QTA (Quarterly Adjustment)', _qta,
                      isDark: isDark, isOptional: true),
                ],
              ),
            ),
            AppSpacing.gapLg,

            // FPA Override Input
            _AdjustmentInput(
              label: 'Enter FPA Amount (Rs)',
              controller: _fpaCtrl,
              onApply: () => setState(() => _fpa = double.tryParse(_fpaCtrl.text) ?? 0),
              isDark: isDark,
            ),
            AppSpacing.gapSm,
            _AdjustmentInput(
              label: 'Enter QTA Amount (Rs)',
              controller: _qtaCtrl,
              onApply: () => setState(() => _qta = double.tryParse(_qtaCtrl.text) ?? 0),
              isDark: isDark,
            ),
            AppSpacing.gapXl,

            // Grand Total
            Container(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('ESTIMATED TOTAL',
                      style: AppTextStyles.titleLarge.copyWith(
                          color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                  Text('Rs ${bill.totalEstimatedBill.toStringAsFixed(0)}',
                      style: AppTextStyles.headlineMedium.copyWith(color: AppColors.accent)),
                ],
              ),
            ),
            AppSpacing.gapXl,

            Text(
              'This is an estimate. Your actual bill may differ due to additional DISCO charges, NJ/NB surcharges, and other levies.',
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

class _SectionHeader extends StatelessWidget {
  final String text;
  final bool isDark;
  const _SectionHeader(this.text, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: AppTextStyles.titleLarge.copyWith(
            color: isDark ? AppColors.nearWhite : AppColors.nearBlack));
  }
}

class _SlabRow extends StatelessWidget {
  final SlabLineItem item;
  final bool isLast;
  final bool isDark;
  const _SlabRow({required this.item, required this.isLast, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Slab ${item.slabMin}–${item.slabMax == 999999 ? "above" : item.slabMax} units',
                      style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark ? AppColors.nearWhite : AppColors.nearBlack),
                    ),
                    Text(
                      '${item.unitsInSlab.toStringAsFixed(0)} units × Rs ${item.ratePerUnit.toStringAsFixed(2)}',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray),
                    ),
                  ],
                ),
              ),
              Text(
                '= Rs ${item.slabTotal.toStringAsFixed(0)}',
                style: AppTextStyles.titleMedium.copyWith(
                    color: isLast ? AppColors.accent
                        : (isDark ? AppColors.nearWhite : AppColors.nearBlack)),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ],
    );
  }
}

class _ChargeRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isDark;
  final bool isOptional;
  const _ChargeRow(this.label, this.amount,
      {required this.isDark, this.isOptional = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
              Text(
                amount == 0 && isOptional ? 'Not applied' : 'Rs ${amount.toStringAsFixed(0)}',
                style: AppTextStyles.bodyMedium.copyWith(
                    color: amount == 0 && isOptional ? AppColors.midGray : AppColors.accent),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ],
    );
  }
}

class _AdjustmentInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onApply;
  final bool isDark;
  const _AdjustmentInput(
      {required this.label, required this.controller, required this.onApply, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.nearWhite : AppColors.nearBlack),
            decoration: InputDecoration(labelText: label),
          ),
        ),
        AppSpacing.gapHMd,
        TextButton(onPressed: onApply, child: const Text('Apply')),
      ],
    );
  }
}
