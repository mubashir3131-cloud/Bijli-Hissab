// lib/screens/history/history_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../models/bill_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';

class HistoryListScreen extends ConsumerWidget {
  final String meterId;
  const HistoryListScreen({super.key, required this.meterId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final billsAsync = ref.watch(billsProvider(meterId));

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => context.push(Routes.historyChart, extra: meterId),
          ),
        ],
      ),
      body: billsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.accent))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (bills) {
          if (bills.isEmpty) return _EmptyHistory(meterId: meterId);
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  itemCount: bills.length,
                  separatorBuilder: (_, __) => AppSpacing.gapSm,
                  itemBuilder: (_, i) => _BillCard(bill: bills[i], isDark: isDark,
                      onTap: () => context.push('/meter/$meterId/bill',
                          extra: {'billId': bills[i].id})),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push(Routes.yearlySummary, extra: meterId),
                        icon: const Icon(Icons.calendar_month_rounded, size: 18),
                        label: const Text('Yearly'),
                      ),
                    ),
                    AppSpacing.gapHMd,
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push(Routes.billComparison, extra: meterId),
                        icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                        label: const Text('Compare'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  final BillModel bill;
  final bool isDark;
  final VoidCallback onTap;
  const _BillCard({required this.bill, required this.isDark, required this.onTap});

  Color _tierColor() {
    switch (bill.tierAtTimeOfBill) {
      case 'lifeline':     return const Color(0xFF1E7E3A);
      case 'protected':    return AppColors.accent;
      default:             return const Color(0xFFC0392B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tierColor = _tierColor();
    final month = _monthYear(bill.billingCycleStart);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 72,
              decoration: BoxDecoration(
                color: tierColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppSpacing.radiusMd),
                  bottomLeft: Radius.circular(AppSpacing.radiusMd),
                ),
              ),
            ),
            AppSpacing.gapHMd,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(month,
                        style: AppTextStyles.titleMedium.copyWith(
                            color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                    Text('${bill.unitsConsumed.toStringAsFixed(0)} units',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.accent)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Rs ${bill.totalEstimatedBill.toStringAsFixed(0)}',
                      style: AppTextStyles.statNumber.copyWith(color: AppColors.accent)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: tierColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(bill.tierAtTimeOfBill.replaceAll('_', '-'),
                        style: AppTextStyles.labelSmall.copyWith(color: tierColor)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _monthYear(DateTime d) {
    const m = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${m[d.month]} ${d.year}';
  }
}

class _EmptyHistory extends StatelessWidget {
  final String meterId;
  const _EmptyHistory({required this.meterId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.history_outlined, size: 72, color: AppColors.midGray),
            AppSpacing.gapXl,
            Text('No history yet',
                style: AppTextStyles.headlineMedium.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
            AppSpacing.gapSm,
            Text('Your bill history will appear here after you add readings.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray),
                textAlign: TextAlign.center),
            AppSpacing.gapXl,
            ElevatedButton.icon(
              onPressed: () => context.push(Routes.addReading, extra: meterId),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add First Reading'),
            ),
          ],
        ),
      ),
    );
  }
}
