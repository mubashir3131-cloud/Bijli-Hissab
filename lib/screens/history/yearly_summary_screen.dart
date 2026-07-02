// lib/screens/history/yearly_summary_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/bill_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class YearlySummaryScreen extends ConsumerStatefulWidget {
  final String meterId;
  const YearlySummaryScreen({super.key, required this.meterId});

  @override
  ConsumerState<YearlySummaryScreen> createState() => _YearlySummaryScreenState();
}

class _YearlySummaryScreenState extends ConsumerState<YearlySummaryScreen> {
  int _year = DateTime.now().year;
  List<BillModel> _bills = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final bills = await ref.read(billRepositoryProvider).getBillsForYear(widget.meterId, _year);
    setState(() {
      _bills = bills;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final totalUnits = _bills.fold(0.0, (s, b) => s + b.unitsConsumed);
    final totalSpend = _bills.fold(0.0, (s, b) => s + b.totalEstimatedBill);
    final avgMonthly = _bills.isEmpty ? 0.0 : totalSpend / _bills.length;
    final highestBill = _bills.isEmpty ? null
        : _bills.reduce((a, b) => a.totalEstimatedBill > b.totalEstimatedBill ? a : b);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Yearly Summary'), backgroundColor: Colors.transparent),
      body: _loading
          ? const Center(child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.accent)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Year toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        color: AppColors.accent,
                        onPressed: () { setState(() => _year--); _load(); },
                      ),
                      Text('$_year',
                          style: AppTextStyles.headlineMedium.copyWith(
                              color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        color: _year < DateTime.now().year ? AppColors.accent : AppColors.midGray,
                        onPressed: _year < DateTime.now().year
                            ? () { setState(() => _year++); _load(); }
                            : null,
                      ),
                    ],
                  ),
                  AppSpacing.gapLg,

                  // Stats grid
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.4,
                    children: [
                      _YearTile('Total Units', '${totalUnits.toStringAsFixed(0)} u', isDark: isDark),
                      _YearTile('Total Spend', 'Rs ${totalSpend.toStringAsFixed(0)}', isDark: isDark),
                      _YearTile('Monthly Avg', 'Rs ${avgMonthly.toStringAsFixed(0)}', isDark: isDark),
                      _YearTile('Highest Bill',
                          highestBill != null ? 'Rs ${highestBill.totalEstimatedBill.toStringAsFixed(0)}' : '—',
                          isDark: isDark),
                    ],
                  ),
                  AppSpacing.gapXl,

                  // 12-month bar chart
                  if (_bills.isNotEmpty) ...[
                    Text('Month-by-Month',
                        style: AppTextStyles.titleLarge.copyWith(
                            color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                    AppSpacing.gapSm,
                    Container(
                      height: 180,
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(
                            color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      ),
                      child: _YearBarChart(bills: _bills, isDark: isDark),
                    ),
                    AppSpacing.gapXl,

                    // Month table
                    Text('Monthly Breakdown',
                        style: AppTextStyles.titleLarge.copyWith(
                            color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                    AppSpacing.gapSm,
                    ..._bills.map((b) => _MonthRow(bill: b, isDark: isDark)),
                  ],

                  AppSpacing.gapLg,
                  Text(
                    'Rates shown are approximate estimates and do not include actual FPA/QTA.',
                    style: AppTextStyles.disclaimer,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }
}

class _YearTile extends StatelessWidget {
  final String label, value;
  final bool isDark;
  const _YearTile(this.label, this.value, {required this.isDark});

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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray)),
          AppSpacing.gapSm,
          Text(value,
              style: AppTextStyles.statNumber.copyWith(color: AppColors.accent),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _YearBarChart extends StatelessWidget {
  final List<BillModel> bills;
  final bool isDark;
  const _YearBarChart({required this.bills, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const months = ['','J','F','M','A','M','J','J','A','S','O','N','D'];
    return BarChart(
      BarChartData(
        barGroups: bills.asMap().entries.map((e) =>
          BarChartGroupData(x: e.key, barRods: [BarChartRodData(
            toY: e.value.totalEstimatedBill,
            color: AppColors.accent,
            width: 14,
            borderRadius: BorderRadius.circular(3),
          )])).toList(),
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
                return Text(months[bills[idx].billingCycleStart.month],
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray));
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  final BillModel bill;
  final bool isDark;
  const _MonthRow({required this.bill, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final tierColor = bill.tierAtTimeOfBill == 'protected'
        ? AppColors.accent : const Color(0xFFC0392B);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(
        children: [
          Text('${m[bill.billingCycleStart.month]} ${bill.billingCycleStart.year}',
              style: AppTextStyles.titleMedium.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          AppSpacing.gapHMd,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: tierColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(bill.tierAtTimeOfBill.replaceAll('_', '-'),
                style: AppTextStyles.labelSmall.copyWith(color: tierColor)),
          ),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${bill.unitsConsumed.toStringAsFixed(0)} u',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.accent)),
            Text('Rs ${bill.totalEstimatedBill.toStringAsFixed(0)}',
                style: AppTextStyles.titleMedium.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          ]),
        ],
      ),
    );
  }
}
