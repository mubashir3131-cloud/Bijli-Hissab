// lib/screens/history/bill_comparison_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/bill_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class BillComparisonScreen extends ConsumerWidget {
  final String meterId;
  const BillComparisonScreen({super.key, required this.meterId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final billsAsync = ref.watch(billsProvider(meterId));

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Bill Comparison'), backgroundColor: Colors.transparent),
      body: billsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.accent))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (bills) {
          if (bills.length < 2) {
            return const Center(child: Padding(
              padding: EdgeInsets.all(AppSpacing.pagePadding),
              child: Text('Need at least 2 months of data for comparison.',
                  textAlign: TextAlign.center),
            ));
          }

          final now = DateTime.now();
          BillModel? thisMonth, lastMonth, sameLastYear;

          for (final b in bills) {
            final d = b.billingCycleStart;
            if (d.year == now.year && d.month == now.month) {
              thisMonth = b;
            } else if (d.year == now.year && d.month == now.month - 1) {
              lastMonth = b;
            } else if (d.year == now.year - 1 && d.month == now.month) {
              sameLastYear = b;
            }
          }

          final periods = [thisMonth, lastMonth, sameLastYear];
          final labels = ['This Month', 'Last Month', 'Same Month\nLast Year'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Three stat cards
                Row(
                  children: List.generate(3, (i) {
                    final b = periods[i];
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: i == 0 ? 0 : AppSpacing.sm / 2,
                          right: i == 2 ? 0 : AppSpacing.sm / 2,
                        ),
                        child: _CompCard(
                          label: labels[i],
                          bill: b,
                          isDark: isDark,
                          isHighlight: i == 0,
                        ),
                      ),
                    );
                  }),
                ),
                AppSpacing.gapXl,

                // Change summary
                if (thisMonth != null && lastMonth != null) ...[
                  _ChangeSummary(
                    current: thisMonth,
                    previous: lastMonth,
                    isDark: isDark,
                  ),
                  AppSpacing.gapLg,
                ],

                // Bar chart
                _ComparisonBarChart(
                  periods: periods,
                  labels: labels,
                  isDark: isDark,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CompCard extends StatelessWidget {
  final String label;
  final BillModel? bill;
  final bool isDark;
  final bool isHighlight;
  const _CompCard({required this.label, this.bill, required this.isDark, this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isHighlight
            ? (isDark ? AppColors.accentDim : AppColors.accentLight)
            : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: isHighlight ? AppColors.accent
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: isHighlight ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(label,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray),
              textAlign: TextAlign.center),
          AppSpacing.gapXs,
          Text(
            bill != null ? '${bill!.unitsConsumed.toStringAsFixed(0)}u' : '—',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.accent),
          ),
          Text(
            bill != null ? 'Rs ${bill!.totalEstimatedBill.toStringAsFixed(0)}' : '—',
            style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? AppColors.nearWhite : AppColors.nearBlack),
          ),
        ],
      ),
    );
  }
}

class _ChangeSummary extends StatelessWidget {
  final BillModel current, previous;
  final bool isDark;
  const _ChangeSummary(
      {required this.current, required this.previous, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final pctChange =
        ((current.totalEstimatedBill - previous.totalEstimatedBill) /
                previous.totalEstimatedBill *
                100);
    final isUp = pctChange > 0;
    final color = isUp ? const Color(0xFFC0392B) : const Color(0xFF1E7E3A);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: color, size: 28),
          AppSpacing.gapHMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUp
                      ? 'Up ${pctChange.abs().toStringAsFixed(1)}% from last month'
                      : 'Down ${pctChange.abs().toStringAsFixed(1)}% from last month',
                  style: AppTextStyles.titleMedium.copyWith(color: color),
                ),
                if (current.tierAtTimeOfBill != previous.tierAtTimeOfBill)
                  Text(
                    'Tier changed: ${previous.tierAtTimeOfBill} → ${current.tierAtTimeOfBill}',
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

class _ComparisonBarChart extends StatelessWidget {
  final List<BillModel?> periods;
  final List<String> labels;
  final bool isDark;
  const _ComparisonBarChart(
      {required this.periods, required this.labels, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final amberShades = [AppColors.accent, AppColors.accentDark, AppColors.midGray];
    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: BarChart(
        BarChartData(
          barGroups: List.generate(3, (i) => BarChartGroupData(
            x: i,
            barRods: [BarChartRodData(
              toY: periods[i]?.totalEstimatedBill ?? 0,
              color: amberShades[i],
              width: 28,
              borderRadius: BorderRadius.circular(4),
            )],
          )),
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
                  const short = ['Now', 'Last', 'LY'];
                  return Text(short[v.toInt()],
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
