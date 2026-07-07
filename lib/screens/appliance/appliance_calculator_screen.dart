// lib/screens/appliance/appliance_calculator_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../logic/calculation_engine.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class ApplianceCalculatorScreen extends ConsumerStatefulWidget {
  final String meterId;
  const ApplianceCalculatorScreen({super.key, required this.meterId});

  @override
  ConsumerState<ApplianceCalculatorScreen> createState() =>
      _ApplianceCalculatorScreenState();
}

class _ApplianceCalculatorScreenState
    extends ConsumerState<ApplianceCalculatorScreen> {
  final List<_Appliance> _appliances = _Appliance.defaults();

  double get _totalMonthlyUnits => _appliances
      .where((a) => a.included)
      .fold(0.0, (s, a) => s + a.monthlyUnits);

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
    final tariff = meter != null
        ? ref.watch(tariffConfigProvider((meter.disco, meter.tariffCategory)))
        : null;

    final totalBillResult = meter != null && tariff != null
        ? calculateBill(
            unitsConsumed: _totalMonthlyUnits,
            tariffCategory: meter.tariffCategory,
            slabs: tariff.slabs,
            fixedCharge: tariff.fixedCharge,
          )
        : null;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
          title: const Text('Appliance Calculator'),
          backgroundColor: Colors.transparent),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                // Info card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded,
                          color: AppColors.accent, size: 20),
                      AppSpacing.gapHSm,
                      Expanded(
                        child: Text(
                          'Estimate how much each appliance costs per month at current tariff rates.',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.nearBlack),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapLg,

                // Appliances
                ..._appliances.asMap().entries.map((e) {
                  final idx = e.key;
                  final ap = e.value;
                  return _ApplianceCard(
                    appliance: ap,
                    isDark: isDark,
                    tariff: tariff,
                    meter: meter,
                    onChanged: (updated) {
                      setState(() => _appliances[idx] = updated);
                    },
                  );
                }),
                const SizedBox(height: 80), // space for sticky footer
              ],
            ),
          ),
          // Sticky total footer
          Container(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              border: Border(
                  top: BorderSide(
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.borderLight)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Monthly Units',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.midGray)),
                        Text('${_totalMonthlyUnits.toStringAsFixed(1)} units',
                            style: AppTextStyles.statNumber
                                .copyWith(color: AppColors.accent)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('≈ Monthly Cost',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.midGray)),
                        Text(
                          totalBillResult != null
                              ? 'Rs ${totalBillResult.totalEstimatedBill.toStringAsFixed(0)}'
                              : '—',
                          style: AppTextStyles.statNumber
                              .copyWith(color: AppColors.accent),
                        ),
                      ],
                    ),
                  ],
                ),
                AppSpacing.gapSm,
                Text(
                  'Based on current tariff rates. Actual cost depends on total household usage.',
                  style: AppTextStyles.disclaimer,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCustomDialog(isDark),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.nearBlack,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Custom'),
      ),
    );
  }

  void _showAddCustomDialog(bool isDark) {
    final nameCtrl = TextEditingController();
    final wattCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Appliance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Appliance Name')),
            AppSpacing.gapSm,
            TextField(
                controller: wattCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Wattage (W)')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final w = double.tryParse(wattCtrl.text) ?? 0;
              setState(() => _appliances.add(_Appliance(
                    name: nameCtrl.text.trim().isEmpty
                        ? 'Custom'
                        : nameCtrl.text.trim(),
                    icon: Icons.electrical_services_rounded,
                    wattage: w,
                    dailyHours: 1,
                    included: true,
                  )));
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _ApplianceCard extends StatelessWidget {
  final _Appliance appliance;
  final bool isDark;
  final dynamic tariff;
  final dynamic meter;
  final ValueChanged<_Appliance> onChanged;
  const _ApplianceCard(
      {required this.appliance,
      required this.isDark,
      this.tariff,
      this.meter,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final units = appliance.monthlyUnits;
    final cost = tariff != null && meter != null
        ? calculateBill(
            unitsConsumed: units,
            tariffCategory: meter.tariffCategory as String,
            slabs: tariff.slabs,
            fixedCharge: tariff.fixedCharge,
          ).totalEstimatedBill
        : units * 35;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: appliance.included
                ? AppColors.accent.withValues(alpha: 0.4)
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: appliance.included
                        ? AppColors.accentLight
                        : AppColors.lightGray,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(appliance.icon,
                      size: 20,
                      color: appliance.included
                          ? AppColors.accent
                          : AppColors.midGray),
                ),
                AppSpacing.gapHSm,
                Expanded(
                  child: Text(appliance.name,
                      style: AppTextStyles.titleMedium.copyWith(
                          color: appliance.included
                              ? (isDark
                                  ? AppColors.nearWhite
                                  : AppColors.nearBlack)
                              : AppColors.midGray)),
                ),
                Switch(
                  value: appliance.included,
                  onChanged: (v) => onChanged(appliance.copyWith(included: v)),
                  activeThumbColor: AppColors.accent,
                ),
              ],
            ),
            if (appliance.included) ...[
              AppSpacing.gapSm,
              Row(
                children: [
                  const Icon(Icons.numbers_rounded,
                      size: 14, color: AppColors.midGray),
                  AppSpacing.gapHSm,
                  Text('Qty ${appliance.quantity}',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.midGray)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    onPressed: appliance.quantity > 1
                        ? () => onChanged(appliance.copyWith(
                            quantity: appliance.quantity - 1))
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    onPressed: () => onChanged(
                        appliance.copyWith(quantity: appliance.quantity + 1)),
                  ),
                ],
              ),
              // Hours slider
              Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 14, color: AppColors.midGray),
                  AppSpacing.gapHSm,
                  Text('${appliance.dailyHours.toStringAsFixed(0)}h/day',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.midGray)),
                  Expanded(
                    child: Slider(
                      value: appliance.dailyHours,
                      min: 0.5,
                      max: 24,
                      divisions: 47,
                      activeColor: AppColors.accent,
                      inactiveColor: AppColors.lightGray,
                      onChanged: (v) =>
                          onChanged(appliance.copyWith(dailyHours: v)),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${units.toStringAsFixed(1)} units/month',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.accent)),
                  Text('≈ Rs ${cost.toStringAsFixed(0)}/month',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.accent)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Appliance {
  final String name;
  final IconData icon;
  final double wattage;
  final double dailyHours;
  final bool included;
  final int quantity;

  const _Appliance({
    required this.name,
    required this.icon,
    required this.wattage,
    required this.dailyHours,
    this.included = true,
    this.quantity = 1,
  });

  double get monthlyUnits => (wattage / 1000) * dailyHours * 30 * quantity;

  _Appliance copyWith({double? dailyHours, bool? included, int? quantity}) =>
      _Appliance(
        name: name,
        icon: icon,
        wattage: wattage,
        dailyHours: dailyHours ?? this.dailyHours,
        included: included ?? this.included,
        quantity: quantity ?? this.quantity,
      );

  static List<_Appliance> defaults() => const [
        _Appliance(
            name: 'Air Conditioner',
            icon: Icons.ac_unit_rounded,
            wattage: 1500,
            dailyHours: 8),
        _Appliance(
            name: 'Refrigerator',
            icon: Icons.kitchen_rounded,
            wattage: 150,
            dailyHours: 24),
        _Appliance(
            name: 'Ceiling Fan',
            icon: Icons.wind_power_rounded,
            wattage: 75,
            dailyHours: 12),
        _Appliance(
            name: 'Iron',
            icon: Icons.iron_rounded,
            wattage: 1000,
            dailyHours: 1),
        _Appliance(
            name: 'Washing Machine',
            icon: Icons.local_laundry_service_rounded,
            wattage: 500,
            dailyHours: 1),
        _Appliance(
            name: 'Water Motor',
            icon: Icons.water_rounded,
            wattage: 750,
            dailyHours: 2),
        _Appliance(
            name: 'Geyser / Heater',
            icon: Icons.hot_tub_rounded,
            wattage: 1500,
            dailyHours: 1),
        _Appliance(
            name: 'LED Bulbs (×5)',
            icon: Icons.lightbulb_rounded,
            wattage: 50,
            dailyHours: 6),
        _Appliance(
            name: 'Television',
            icon: Icons.tv_rounded,
            wattage: 100,
            dailyHours: 5),
      ];
}
