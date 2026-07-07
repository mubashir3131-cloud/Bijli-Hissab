import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/simple_locale.dart';
import '../../logic/calculation_engine.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/providers.dart';

class TestMeterScreen extends ConsumerStatefulWidget {
  const TestMeterScreen({super.key});

  @override
  ConsumerState<TestMeterScreen> createState() => _TestMeterScreenState();
}

class _TestMeterScreenState extends ConsumerState<TestMeterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _previousCtrl = TextEditingController(text: '14584');
  final _currentCtrl = TextEditingController(text: '14749');
  final _paidBillCtrl = TextEditingController(text: '2709');

  String _disco = 'MEPCO';
  String _category = AppConstants.categoryProtected;
  BillResult? _result;
  double? _units;
  double? _paidBill;
  String? _error;

  @override
  void dispose() {
    _previousCtrl.dispose();
    _currentCtrl.dispose();
    _paidBillCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _result = null;
      _units = null;
      _paidBill = null;
    });

    final previous = double.tryParse(_previousCtrl.text.trim());
    final current = double.tryParse(_currentCtrl.text.trim());
    final paid = double.tryParse(_paidBillCtrl.text.trim());

    if (previous == null || current == null) {
      setState(() => _error = t(
          context,
          'Please enter valid previous and current readings.',
          'براہِ کرم درست پچھلی اور موجودہ ریڈنگ درج کریں۔'));
      return;
    }
    if (current < previous) {
      setState(() => _error = t(
          context,
          'Current reading cannot be less than previous reading.',
          'موجودہ ریڈنگ پچھلی ریڈنگ سے کم نہیں ہو سکتی۔'));
      return;
    }

    final tariff = ref.read(tariffConfigProvider((_disco, _category)));
    final units = current - previous;
    final result = calculateBill(
      unitsConsumed: units,
      tariffCategory: _category,
      slabs: tariff.slabs,
      fixedCharge: tariff.fixedCharge,
    );

    setState(() {
      _units = units;
      _result = result;
      _paidBill = paid;
    });
  }

  InputDecoration _inputDecoration(String label, String hint) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final result = _result;
    final units = _units;
    final paid = _paidBill;
    final diff = result != null && paid != null
        ? result.totalEstimatedBill - paid
        : null;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(t(context, 'Test Previous Bill', 'پچھلا بل ٹیسٹ کریں')),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: AppColors.accentLight,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.science_rounded,
                              color: AppColors.accent),
                          AppSpacing.gapHSm,
                          Expanded(
                            child: Text(
                              t(
                                context,
                                'Use this as a temporary calculator to compare your paid bill with the app estimate. This data is not saved.',
                                'اپنے ادا شدہ بل کو ایپ کے اندازے سے ملانے کے لیے یہ عارضی کیلکولیٹر استعمال کریں۔ یہ ڈیٹا محفوظ نہیں ہوتا۔',
                              ),
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: AppColors.nearBlack),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapXl,
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _disco,
                            decoration: _inputDecoration(
                                t(context, 'DISCO', 'بجلی کمپنی'), ''),
                            items: AppConstants.discoList
                                .map((d) =>
                                    DropdownMenuItem(value: d, child: Text(d)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _disco = v ?? _disco),
                          ),
                        ),
                        AppSpacing.gapHMd,
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration: _inputDecoration(
                                t(context, 'Category', 'کیٹیگری'), ''),
                            items: [
                              DropdownMenuItem(
                                value: AppConstants.categoryLifeline,
                                child:
                                    Text(t(context, 'Lifeline', 'لائف لائن')),
                              ),
                              DropdownMenuItem(
                                value: AppConstants.categoryProtected,
                                child:
                                    Text(t(context, 'Protected', 'پروٹیکٹڈ')),
                              ),
                              DropdownMenuItem(
                                value: AppConstants.categoryNonProtected,
                                child: Text(t(
                                    context, 'Non-Protected', 'نان پروٹیکٹڈ')),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _category = v ?? _category),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapLg,
                    TextFormField(
                      controller: _previousCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                      decoration: _inputDecoration(
                          t(context, 'Previous Reading', 'پچھلی ریڈنگ'),
                          '14584'),
                    ),
                    AppSpacing.gapLg,
                    TextFormField(
                      controller: _currentCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                      decoration: _inputDecoration(
                          t(context, 'Current Reading', 'موجودہ ریڈنگ'),
                          '14749'),
                    ),
                    AppSpacing.gapLg,
                    TextFormField(
                      controller: _paidBillCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                      decoration: _inputDecoration(
                          t(context, 'Paid Bill Amount (optional)',
                              'ادا شدہ بل رقم، اختیاری'),
                          '2709'),
                    ),
                    AppSpacing.gapXl,
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _calculate,
                        icon: const Icon(Icons.calculate_rounded),
                        label: Text(t(
                            context, 'Calculate Test Bill', 'ٹیسٹ بل نکالیں')),
                      ),
                    ),
                    if (_error != null) ...[
                      AppSpacing.gapLg,
                      Text(_error!,
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.statusRedLight)),
                    ],
                    if (result != null && units != null) ...[
                      AppSpacing.gapXl,
                      Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.all(AppSpacing.cardPaddingLarge),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceDark
                              : AppColors.surfaceLight,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusXl),
                          border: Border.all(
                              color: isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t(context, 'Result', 'نتیجہ'),
                                style: AppTextStyles.headlineSmall.copyWith(
                                    color: isDark
                                        ? AppColors.nearWhite
                                        : AppColors.nearBlack)),
                            AppSpacing.gapMd,
                            _ResultLine(
                                label: t(context, 'Units', 'یونٹ'),
                                value: units.toStringAsFixed(0)),
                            _ResultLine(
                                label: t(context, 'Energy + taxes estimate',
                                    'توانائی + ٹیکس اندازہ'),
                                value:
                                    'Rs ${result.totalEstimatedBill.toStringAsFixed(0)}'),
                            if (paid != null)
                              _ResultLine(
                                  label: t(context, 'Your paid bill',
                                      'آپ کا ادا شدہ بل'),
                                  value: 'Rs ${paid.toStringAsFixed(0)}'),
                            if (diff != null)
                              _ResultLine(
                                label: t(context, 'Difference', 'فرق'),
                                value:
                                    'Rs ${diff.abs().toStringAsFixed(0)} ${diff >= 0 ? t(context, 'higher', 'زیادہ') : t(context, 'lower', 'کم')}',
                              ),
                            AppSpacing.gapMd,
                            Text(
                              t(
                                context,
                                'Difference is normal because real bills can include subsidy, FPA/FCA, arrears, TV fee, surcharges, and adjustments.',
                                'فرق آ سکتا ہے کیونکہ اصل بل میں سبسڈی، FPA/FCA، بقایا جات، ٹی وی فیس، سرچارجز اور ایڈجسٹمنٹ شامل ہو سکتی ہیں۔',
                              ),
                              style: AppTextStyles.disclaimer,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.midGray))),
          Text(value,
              style:
                  AppTextStyles.titleMedium.copyWith(color: AppColors.accent)),
        ],
      ),
    );
  }
}
