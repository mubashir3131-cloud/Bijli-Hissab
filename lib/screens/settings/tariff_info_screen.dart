// lib/screens/settings/tariff_info_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class TariffInfoScreen extends ConsumerWidget {
  const TariffInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text("Understanding Your Bill"),
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: () => ref.read(tariffRepositoryProvider).refresh(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Refresh'),
            style: TextButton.styleFrom(foregroundColor: AppColors.accent),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          _InfoCard(
            icon: Icons.spa_rounded,
            title: 'Lifeline Category',
            body: 'Consumers using up to 100 units per month qualify for the lowest subsidised rate. This is the Lifeline category and benefits the most vulnerable households.',
            isDark: isDark,
          ),
          _InfoCard(
            icon: Icons.shield_rounded,
            title: 'Protected Category',
            body: 'Consumers using up to 200 units per month get protected (subsidised) rates. Once you cross 200 units, your ENTIRE bill switches to the Non-Protected commercial rate — it\'s not just the extra units.',
            isDark: isDark,
            highlight: true,
          ),
          _InfoCard(
            icon: Icons.trending_up_rounded,
            title: 'Non-Protected Category',
            body: 'Consumers using over 200 units per month pay the full commercial rate. This can be 2–3× higher than protected rates. Each additional slab of 100 units has a progressively higher rate per unit.',
            isDark: isDark,
          ),
          AppSpacing.gapLg,

          // Slab rates table
          Text('Current Slab Rates (Approximate)',
              style: AppTextStyles.titleLarge.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
          AppSpacing.gapSm,
          _SlabTable(isDark: isDark),
          AppSpacing.gapXl,

          _InfoCard(
            icon: Icons.local_gas_station_rounded,
            title: 'Fuel Price Adjustment (FPA)',
            body: 'Added monthly by your DISCO based on the cost of fuel used to generate electricity. It can be positive (adding to your bill) or negative (reducing it). Announced monthly by NEPRA.',
            isDark: isDark,
          ),
          _InfoCard(
            icon: Icons.calendar_month_rounded,
            title: 'Quarterly Tariff Adjustment (QTA)',
            body: 'A charge announced quarterly by NEPRA to adjust for changes in the cost of electricity generation and distribution.',
            isDark: isDark,
          ),
          _InfoCard(
            icon: Icons.receipt_long_rounded,
            title: 'GST & Other Taxes',
            body: '18% GST is estimated on the taxable bill base used by the calculator: energy charge, fixed charge, and adjustment amounts. Actual DISCO bills may also include ED, TV fee, surcharges, and monthly FCA/FPA or QTA lines.',
            isDark: isDark,
          ),
          _InfoCard(
            icon: Icons.home_rounded,
            title: 'Fixed Monthly Charge',
            body: 'A fixed amount charged every month. In the CY-2026 residential schedule, this can vary by usage slab, so the calculator stores fixed charge per slab where available.',
            isDark: isDark,
          ),
          AppSpacing.gapLg,
          Text(
            'Rates above are approximate and based on latest publicly available NEPRA tariff schedule. Verify at nepra.org.pk',
            style: AppTextStyles.disclaimer,
            textAlign: TextAlign.center,
          ),
          AppSpacing.gapXl,
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title, body;
  final bool isDark, highlight;
  const _InfoCard({
    required this.icon, required this.title, required this.body,
    required this.isDark, this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: highlight
            ? (isDark ? AppColors.accentDim : AppColors.accentLight)
            : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: highlight ? AppColors.accent.withValues(alpha: 0.4)
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: highlight ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: const BoxDecoration(color: AppColors.accentLight, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          AppSpacing.gapHMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTextStyles.titleLarge.copyWith(
                        color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                AppSpacing.gapSm,
                Text(body,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.midGray)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlabTable extends StatelessWidget {
  final bool isDark;
  const _SlabTable({required this.isDark});

  @override
  Widget build(BuildContext context) {
    // Approximate CY-2026 A-1 residential consumer-end rates from S.R.O 279(I)/2026.
    final rows = [
      _SlabRow('Lifeline', '1–50', 'Rs 3.95', 'Rs 0', const Color(0xFF1E7E3A)),
      _SlabRow('Lifeline', '51–100', 'Rs 7.74', 'Rs 0', const Color(0xFF1E7E3A)),
      _SlabRow('Protected', '1–100', 'Rs 10.54', 'Rs 200', AppColors.accent),
      _SlabRow('Protected', '101–200', 'Rs 13.01', 'Rs 300', AppColors.accent),
      _SlabRow('Non-Prot.', '1–100', 'Rs 22.44', 'Rs 275', const Color(0xFFC0392B)),
      _SlabRow('Non-Prot.', '101–200', 'Rs 28.91', 'Rs 300', const Color(0xFFC0392B)),
      _SlabRow('Non-Prot.', '201–300', 'Rs 33.10', 'Rs 350', const Color(0xFFC0392B)),
      _SlabRow('Non-Prot.', '301–400', 'Rs 36.46', 'Rs 400', const Color(0xFFC0392B)),
      _SlabRow('Non-Prot.', '401–500', 'Rs 38.95', 'Rs 500', const Color(0xFFC0392B)),
      _SlabRow('Non-Prot.', '501–600', 'Rs 40.22', 'Rs 675', const Color(0xFFC0392B)),
      _SlabRow('Non-Prot.', '601–700', 'Rs 41.85', 'Rs 675', const Color(0xFFC0392B)),
      _SlabRow('Non-Prot.', '700+', 'Rs 47.20', 'Rs 675', const Color(0xFFC0392B)),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSpacing.radiusMd),
                topRight: Radius.circular(AppSpacing.radiusMd),
              ),
            ),
            child: Row(
              children: [
                Expanded(child: Text('Category',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.nearBlack))),
                Expanded(child: Text('Slab (Units)',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.nearBlack))),
                Expanded(child: Text('Rate/Unit',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.nearBlack))),
                Text('Fixed',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.nearBlack)),
              ],
            ),
          ),
          ...rows.asMap().entries.map((e) {
            final r = e.value;
            final isEven = e.key % 2 == 0;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              color: isEven
                  ? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight)
                  : (isDark ? AppColors.charcoal : AppColors.paleGray),
              child: Row(
                children: [
                  Expanded(child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: r.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(r.category,
                        style: AppTextStyles.labelSmall.copyWith(color: r.color)),
                  )),
                  Expanded(child: Text(r.slab,
                      style: AppTextStyles.bodySmall.copyWith(
                          color: isDark ? AppColors.nearWhite : AppColors.nearBlack))),
                  Expanded(
                    child: Text(r.rate,
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.accent,
                            fontWeight: FontWeight.w600)),
                  ),
                  Text(r.fixed,
                      style: AppTextStyles.bodySmall.copyWith(
                          color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SlabRow {
  final String category, slab, rate, fixed;
  final Color color;
  const _SlabRow(this.category, this.slab, this.rate, this.fixed, this.color);
}
