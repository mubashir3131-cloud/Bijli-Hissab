// lib/screens/meter/meter_detail_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../models/reading_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class MeterDetailScreen extends ConsumerWidget {
  final String meterId;
  const MeterDetailScreen({super.key, required this.meterId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metersAsync = ref.watch(metersProvider);
    final meters = metersAsync.value;
    final meter = meters == null || meters.isEmpty
        ? null
        : meters.firstWhere(
            (m) => m.id == meterId,
            orElse: () => meters.first,
          );
    if (meter == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        appBar: AppBar(
          title: Text(meter.name),
          backgroundColor: Colors.transparent,
          actions: [
            IconButton(
              icon: const Icon(Icons.add_rounded),
              onPressed: () => context.push('/reading/add', extra: meterId),
            ),
          ],
          bottom: TabBar(
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.midGray,
            indicatorColor: AppColors.accent,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Readings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(meterId: meterId, isDark: isDark),
            _ReadingsTab(meterId: meterId, isDark: isDark),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  final String meterId;
  final bool isDark;
  const _OverviewTab({required this.meterId, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metersAsync = ref.watch(metersProvider);
    final meters = metersAsync.value;
    final meter = meters == null || meters.isEmpty
        ? null
        : meters.firstWhere(
            (m) => m.id == meterId,
            orElse: () => meters.first,
          );
    final dashState = ref.watch(dashboardStateProvider(meterId));
    final readingsAsync = ref.watch(readingsProvider(meterId));
    final readings = readingsAsync.value ?? [];

    if (meter == null) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Meter info card
          _InfoCard(meter: meter, isDark: isDark),
          AppSpacing.gapLg,

          // Stats grid
          if (dashState != null) ...[
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.4,
              children: [
                _StatTile(
                    label: 'Units This Cycle',
                    value: dashState.unitsUsedSoFar.toStringAsFixed(0),
                    unit: 'units', isDark: isDark),
                _StatTile(
                    label: '≈ Rs This Cycle',
                    value: 'Rs ${dashState.liveCostSoFar.totalEstimatedBill.toStringAsFixed(0)}',
                    unit: 'estimated', isDark: isDark),
                _StatTile(
                    label: 'Days Remaining',
                    value: '${dashState.daysRemaining}',
                    unit: 'days', isDark: isDark),
                _StatTile(
                    label: 'Projected Bill',
                    value: dashState.projection.projectedBill != null
                        ? 'Rs ${dashState.projection.projectedBill!.totalEstimatedBill.toStringAsFixed(0)}'
                        : '—',
                    unit: 'by cycle-end', isDark: isDark),
              ],
            ),
            AppSpacing.gapLg,
          ],

          // Mini bar chart
          if (readings.length > 1) ...[
            Text('Usage Trend',
                style: AppTextStyles.titleLarge.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
            AppSpacing.gapSm,
            _UsageBarChart(readings: readings.take(6).toList(), isDark: isDark),
            AppSpacing.gapLg,
          ],

          // Bill estimate + actions
          if (dashState != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimated Bill',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.darkGray)),
                  Text(
                    'Rs ${dashState.liveCostSoFar.totalEstimatedBill.toStringAsFixed(0)}',
                    style: AppTextStyles.heroNumberSmall.copyWith(color: AppColors.accent),
                  ),
                  Text('Based on ${dashState.unitsUsedSoFar.toStringAsFixed(0)} units used so far',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.darkGray)),
                  AppSpacing.gapSm,
                  TextButton(
                    onPressed: () => context.push(
                        '/meter/$meterId/bill', extra: <String, dynamic>{}),
                    child: const Text('View Full Breakdown →'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadingsTab extends ConsumerWidget {
  final String meterId;
  final bool isDark;
  const _ReadingsTab({required this.meterId, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readingsAsync = ref.watch(readingsProvider(meterId));

    return readingsAsync.when(
      loading: () => const Center(
          child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.accent))),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (readings) {
        if (readings.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.history_outlined, size: 64, color: AppColors.midGray),
                AppSpacing.gapLg,
                Text('No readings yet',
                    style: AppTextStyles.headlineSmall.copyWith(
                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                AppSpacing.gapSm,
                Text('Add your first reading to get started.',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray)),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          itemCount: readings.length,
          separatorBuilder: (_, __) => AppSpacing.gapSm,
          itemBuilder: (_, i) => _ReadingListItem(
              reading: readings[i], isDark: isDark, meterId: meterId, ref: ref),
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final dynamic meter;
  final bool isDark;
  const _InfoCard({required this.meter, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: const BoxDecoration(
                color: AppColors.accentLight, shape: BoxShape.circle),
            child: const Icon(Icons.home_rounded, color: AppColors.accent, size: 26),
          ),
          AppSpacing.gapHMd,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Chip(meter.disco),
                  AppSpacing.gapHSm,
                  _Chip(meter.tariffCategory.replaceAll('_', '-')),
                ],
              ),
              AppSpacing.gapXs,
              Text('Cycle starts day ${meter.billingCycleStartDay} of each month',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
      ),
      child: Text(label.toUpperCase(),
          style: AppTextStyles.labelSmall.copyWith(color: AppColors.accent)),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label, value, unit;
  final bool isDark;
  const _StatTile(
      {required this.label, required this.value, required this.unit, required this.isDark});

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
          Text(label,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray)),
          AppSpacing.gapSm,
          Text(value,
              style: AppTextStyles.statNumber.copyWith(color: AppColors.accent),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(unit,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray)),
        ],
      ),
    );
  }
}

class _UsageBarChart extends StatelessWidget {
  final List<ReadingModel> readings;
  final bool isDark;
  const _UsageBarChart({required this.readings, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final sorted = List<ReadingModel>.from(readings)
      ..sort((a, b) => a.readingDate.compareTo(b.readingDate));

    return Container(
      height: 160,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: BarChart(
        BarChartData(
          barGroups: sorted.asMap().entries.map((e) {
            final units = e.value.unitsConsumed ?? 0;
            return BarChartGroupData(x: e.key, barRods: [
              BarChartRodData(
                toY: units,
                color: AppColors.accent,
                width: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            ]);
          }).toList(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: AppColors.midGray.withValues(alpha: 0.2), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx >= sorted.length) return const SizedBox();
                  final d = sorted[idx].readingDate;
                  const months = ['','J','F','M','A','M','J','J','A','S','O','N','D'];
                  return Text(months[d.month],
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

class _ReadingListItem extends StatelessWidget {
  final ReadingModel reading;
  final bool isDark;
  final String meterId;
  final WidgetRef ref;
  const _ReadingListItem(
      {required this.reading, required this.isDark, required this.meterId, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(reading.id),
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
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Reading?'),
            content: const Text('This will remove this reading from your history.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD93025)),
                  child: const Text('Delete')),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) async {
        await ref.read(readingRepositoryProvider).deleteReading(meterId, reading.id);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${reading.readingDate.day}/${reading.readingDate.month}/${reading.readingDate.year}',
                  style: AppTextStyles.titleMedium.copyWith(
                      color: isDark ? AppColors.nearWhite : AppColors.nearBlack),
                ),
                Text(
                  '${reading.readingValue.toStringAsFixed(0)} kWh',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray),
                ),
              ],
            ),
            const Spacer(),
            if (reading.unitsConsumed != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${reading.unitsConsumed!.toStringAsFixed(0)} units',
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.accent),
                  ),
                  Text('consumed',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.midGray)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
