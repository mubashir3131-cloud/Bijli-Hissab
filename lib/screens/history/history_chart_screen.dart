// lib/screens/history/history_chart_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/bill_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class HistoryChartScreen extends ConsumerStatefulWidget {
  final String meterId;
  const HistoryChartScreen({super.key, required this.meterId});

  @override
  ConsumerState<HistoryChartScreen> createState() => _HistoryChartScreenState();
}

class _HistoryChartScreenState extends ConsumerState<HistoryChartScreen> {
  int _monthRange = 6;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final billsAsync = ref.watch(billsProvider(widget.meterId));

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Usage Chart'), backgroundColor: Colors.transparent),
      body: billsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.accent))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (bills) {
          final limited = bills.take(_monthRange).toList().reversed.toList();
          if (limited.isEmpty) {
            return const Center(child: Text('No data yet'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Range selector
                Row(
                  children: [
                    _RangeChip('6 Months', 6, _monthRange, () => setState(() => _monthRange = 6)),
                    AppSpacing.gapHSm,
                    _RangeChip('12 Months', 12, _monthRange, () => setState(() => _monthRange = 12)),
                  ],
                ),
                AppSpacing.gapXl,

                // Units line chart
                Text('Monthly Units Consumed',
                    style: AppTextStyles.titleLarge.copyWith(
                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                AppSpacing.gapSm,
                _UnitsLineChart(bills: limited, isDark: isDark),
                AppSpacing.gapXl,

                // Bill bar chart
                Text('Monthly Bill Amount (Rs)',
                    style: AppTextStyles.titleLarge.copyWith(
                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                AppSpacing.gapSm,
                _BillBarChart(bills: limited, isDark: isDark),
                AppSpacing.gapXl,

                // Summary stats
                _SummaryStats(bills: limited, isDark: isDark),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final int value;
  final int selected;
  final VoidCallback onTap;
  const _RangeChip(this.label, this.value, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.accent : AppColors.midGray),
        ),
        child: Text(label,
            style: AppTextStyles.labelMedium.copyWith(
                color: isSelected ? AppColors.nearBlack : AppColors.midGray)),
      ),
    );
  }
}

class _UnitsLineChart extends StatelessWidget {
  final List<BillModel> bills;
  final bool isDark;
  const _UnitsLineChart({required this.bills, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: bills.asMap().entries.map((e) =>
                  FlSpot(e.key.toDouble(), e.value.unitsConsumed)).toList(),
              isCurved: true,
              color: AppColors.accent,
              barWidth: 2.5,
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.accent.withValues(alpha: 0.12),
              ),
              dotData: FlDotData(
                show: true,
                getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.accent,
                  strokeWidth: 0,
                ),
              ),
            ),
          ],
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: AppColors.midGray.withValues(alpha: 0.2), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx >= bills.length) return const SizedBox();
                  const m = ['','J','F','M','A','M','J','J','A','S','O','N','D'];
                  return Text(m[bills[idx].billingCycleStart.month],
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray));
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        ),
      ),
    );
  }
}

class _BillBarChart extends StatelessWidget {
  final List<BillModel> bills;
  final bool isDark;
  const _BillBarChart({required this.bills, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: BarChart(
        BarChartData(
          barGroups: bills.asMap().entries.map((e) =>
            BarChartGroupData(x: e.key, barRods: [
              BarChartRodData(
                toY: e.value.totalEstimatedBill,
                color: AppColors.accent,
                width: 18,
                borderRadius: BorderRadius.circular(4),
              ),
            ])).toList(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: AppColors.midGray.withValues(alpha: 0.2), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx >= bills.length) return const SizedBox();
                  const m = ['','J','F','M','A','M','J','J','A','S','O','N','D'];
                  return Text(m[bills[idx].billingCycleStart.month],
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray));
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        ),
      ),
    );
  }
}

class _SummaryStats extends StatelessWidget {
  final List<BillModel> bills;
  final bool isDark;
  const _SummaryStats({required this.bills, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (bills.isEmpty) return const SizedBox();
    final highest = bills.reduce((a, b) => a.unitsConsumed > b.unitsConsumed ? a : b);
    final lowest  = bills.reduce((a, b) => a.unitsConsumed < b.unitsConsumed ? a : b);
    final avg = bills.map((b) => b.unitsConsumed).reduce((a, b) => a + b) / bills.length;
    const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

    return Row(
      children: [
        Expanded(child: _SumTile('Highest', '${highest.unitsConsumed.toStringAsFixed(0)} units',
            m[highest.billingCycleStart.month], isDark: isDark)),
        AppSpacing.gapHSm,
        Expanded(child: _SumTile('Lowest', '${lowest.unitsConsumed.toStringAsFixed(0)} units',
            m[lowest.billingCycleStart.month], isDark: isDark)),
        AppSpacing.gapHSm,
        Expanded(child: _SumTile('Average', '${avg.toStringAsFixed(0)} units',
            'per month', isDark: isDark)),
      ],
    );
  }
}

class _SumTile extends StatelessWidget {
  final String label, value, sub;
  final bool isDark;
  const _SumTile(this.label, this.value, this.sub, {required this.isDark});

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
        children: [
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray)),
          AppSpacing.gapXs,
          Text(value, style: AppTextStyles.titleMedium.copyWith(color: AppColors.accent),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(sub, style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray),
              maxLines: 1),
        ],
      ),
    );
  }
}
