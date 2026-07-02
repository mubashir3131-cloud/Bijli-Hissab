// lib/screens/settings/manage_meters_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../models/meter_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';

class ManageMetersScreen extends ConsumerWidget {
  const ManageMetersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final metersAsync = ref.watch(metersProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Manage Meters'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: AppColors.accent,
            onPressed: () => context.push(Routes.addMeterSetup, extra: {'isSetup': false}),
          ),
        ],
      ),
      body: metersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.accent))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (meters) => ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            if (meters.isEmpty)
              _EmptyState(isDark: isDark)
            else ...[
              Text('Active Meters',
                  style: AppTextStyles.titleLarge.copyWith(
                      color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
              AppSpacing.gapSm,
              ...meters.map((m) => _MeterManageCard(meter: m, isDark: isDark, ref: ref)),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.addMeterSetup, extra: {'isSetup': false}),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.nearBlack,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Meter'),
      ),
    );
  }
}

class _MeterManageCard extends StatelessWidget {
  final MeterModel meter;
  final bool isDark;
  final WidgetRef ref;
  const _MeterManageCard({required this.meter, required this.isDark, required this.ref});

  Future<void> _archive(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive Meter?'),
        content: const Text('Archived meters are hidden but their history is preserved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Archive')),
        ],
      ),
    ) ?? false;
    if (confirmed) {
      await ref.read(meterRepositoryProvider).archiveMeter(meter.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44, height: 44,
          decoration: const BoxDecoration(color: AppColors.accentLight, shape: BoxShape.circle),
          child: const Icon(Icons.electric_meter_rounded, color: AppColors.accent),
        ),
        title: Text(meter.name,
            style: AppTextStyles.titleMedium.copyWith(
                color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
        subtitle: Text('${meter.disco} · ${meter.tariffCategory}',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.midGray)),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded, color: AppColors.midGray),
          onSelected: (action) {
            if (action == 'archive') _archive(context);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'archive', child: Row(children: [
              Icon(Icons.archive_outlined, color: AppColors.midGray, size: 18),
              SizedBox(width: 8),
              Text('Archive'),
            ])),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;
  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSpacing.gapXxl,
          const Icon(Icons.electric_meter_outlined, size: 72, color: AppColors.midGray),
          AppSpacing.gapXl,
          Text('No meters yet',
              style: AppTextStyles.headlineSmall.copyWith(
                  color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
        ],
      ),
    );
  }
}
