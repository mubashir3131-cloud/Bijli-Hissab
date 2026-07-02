// lib/screens/settings/export_screen.dart
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';

class ExportScreen extends StatelessWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Export Data'), backgroundColor: Colors.transparent),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100, height: 100,
                decoration: const BoxDecoration(color: AppColors.accentLight, shape: BoxShape.circle),
                child: const Icon(Icons.file_download_rounded, size: 56, color: AppColors.accent),
              ),
              AppSpacing.gapXl,
              Text('Export Data',
                  style: AppTextStyles.headlineMedium.copyWith(
                      color: isDark ? AppColors.nearWhite : AppColors.nearBlack)),
              AppSpacing.gapSm,
              Text('Export your full meter reading history as a PDF or Excel spreadsheet.',
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.midGray),
                  textAlign: TextAlign.center),
              AppSpacing.gapXxl,
              Container(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.construction_rounded, color: AppColors.accent),
                    AppSpacing.gapHMd,
                    Expanded(
                      child: Text(
                        'Export coming in the next update. We\'re building PDF and Excel support now.',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.nearBlack),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapXl,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('Export as PDF'),
                ),
              ),
              AppSpacing.gapSm,
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.table_chart_rounded),
                  label: const Text('Export as Excel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
