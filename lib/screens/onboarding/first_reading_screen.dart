// lib/screens/onboarding/first_reading_screen.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/providers.dart';
import '../../logic/calculation_engine.dart';
import '../../models/bill_model.dart';
import '../../models/reading_model.dart';
import '../../services/meter_ocr_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/simple_locale.dart';

class FirstReadingScreen extends ConsumerStatefulWidget {
  final String meterId;
  const FirstReadingScreen({super.key, required this.meterId});

  @override
  ConsumerState<FirstReadingScreen> createState() => _FirstReadingScreenState();
}

class _FirstReadingScreenState extends ConsumerState<FirstReadingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _previousCtrl = TextEditingController();
  DateTime _readingDate = DateTime.now();
  bool _saving = false;
  bool _ocrLoading = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _readingDate,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              Theme.of(ctx).colorScheme.copyWith(primary: AppColors.accent),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _readingDate = picked);
  }

  Future<void> _showPhotoOptions() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Take meter photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      await _pickAndExtractReading(source);
    }
  }

  Future<void> _pickAndExtractReading(ImageSource source) async {
    if (kIsWeb) {
      _showMessage(
        'Photo OCR is available in Android/iOS app. Please type the reading manually on web.',
      );
      return;
    }

    var shouldShowResult = false;
    String? detectedReading;
    Object? error;

    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null) return;

      shouldShowResult = true;
      if (mounted) {
        setState(() => _ocrLoading = true);
        _showOcrLoadingDialog();
      }

      detectedReading =
          await MeterOcrService().extractReadingFromImagePath(image.path);
    } catch (e) {
      error = e;
    } finally {
      if (mounted && _ocrLoading) {
        Navigator.of(context, rootNavigator: true).pop();
        setState(() => _ocrLoading = false);
      }
    }

    if (!mounted || !shouldShowResult) return;
    if (error != null || detectedReading == null) {
      _showMessage('Could not detect meter reading. Please type it manually.');
      return;
    }

    setState(() {
      _currentCtrl.value = TextEditingValue(
        text: detectedReading!,
        selection: TextSelection.collapsed(offset: detectedReading.length),
      );
    });
    _formKey.currentState?.validate();
    _showMessage('Detected meter reading: $detectedReading');
  }

  void _showOcrLoadingDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Expanded(child: Text('Reading meter photo...')),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final current = double.parse(_currentCtrl.text.trim());
      final previousText = _previousCtrl.text.trim();
      final previous =
          previousText.isEmpty ? null : double.tryParse(previousText);

      if (previousText.isNotEmpty && previous == null) {
        throw Exception('Previous reading is invalid.');
      }
      if (previous != null && previous > current) {
        throw Exception(
            'Previous reading cannot be greater than current reading.');
      }

      final readingRepo = ref.read(readingRepositoryProvider);
      final meter =
          await ref.read(meterRepositoryProvider).getMeter(widget.meterId);
      final cycleStart = meter == null
          ? DateTime(_readingDate.year, _readingDate.month, 1)
          : _cycleStartForReading(meter.billingCycleStartDay);

      if (previous != null) {
        // Store the previous-bill reading as the cycle baseline. The dashboard
        // logic uses the last reading before the cycle start as the base value.
        await readingRepo.addReading(ReadingModel(
          id: '',
          meterId: widget.meterId,
          readingValue: previous,
          readingDate: cycleStart.subtract(const Duration(days: 1)),
          unitsConsumed: 0,
          isManualEntry: true,
          createdAt: DateTime.now(),
          notes: 'Previous bill reading entered during setup',
        ));
      }

      final unitsConsumed = previous == null ? 0.0 : current - previous;
      final reading = ReadingModel(
        id: '',
        meterId: widget.meterId,
        readingValue: current,
        readingDate: _readingDate,
        unitsConsumed: unitsConsumed,
        isManualEntry: true,
        createdAt: DateTime.now(),
      );
      final readingId = await readingRepo.addReading(reading);

      if (meter != null) {
        final tariff = ref.read(
          tariffConfigProvider((meter.disco, meter.tariffCategory)),
        );
        final bill = calculateBill(
          unitsConsumed: unitsConsumed,
          tariffCategory: meter.tariffCategory,
          slabs: tariff.slabs,
          fixedCharge: tariff.fixedCharge,
          gstPercent: AppConstants.defaultGstPercent,
        );
        await ref.read(billRepositoryProvider).saveBill(
              BillModel(
                id: '',
                meterId: widget.meterId,
                readingId: readingId,
                unitsConsumed: unitsConsumed,
                energyCharge: bill.energyCharge,
                fixedCharge: bill.fixedCharge,
                fpaAmount: 0,
                qtaAmount: 0,
                gstAmount: bill.gstAmount,
                totalEstimatedBill: bill.totalEstimatedBill,
                billingCycleStart: cycleStart,
                billingCycleEnd: cycleStart.add(
                  Duration(days: AppConstants.defaultBillingCycleDays),
                ),
                tierAtTimeOfBill: meter.tariffCategory,
                discoAtTimeOfBill: meter.disco,
                createdAt: DateTime.now(),
                slabBreakdown:
                    bill.slabItems.map((item) => item.toMap()).toList(),
              ),
            );
      }

      // Mark onboarding complete.
      await ref
          .read(sharedPreferencesProvider)
          .setBool(AppConstants.prefOnboardingDone, true);

      if (!mounted) return;
      context.go(Routes.home);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving reading: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  DateTime _cycleStartForReading(int startDay) {
    if (_readingDate.day >= startDay) {
      return DateTime(_readingDate.year, _readingDate.month, startDay);
    }
    final previousMonth =
        DateTime(_readingDate.year, _readingDate.month - 1, 1);
    return DateTime(previousMonth.year, previousMonth.month, startDay);
  }

  @override
  void dispose() {
    _currentCtrl.dispose();
    _previousCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateStr =
        '${_readingDate.day} / ${_readingDate.month} / ${_readingDate.year}';

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.gapXl,
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                      color: AppColors.accentLight, shape: BoxShape.circle),
                  child: const Icon(Icons.electric_meter_rounded,
                      size: 32, color: AppColors.accent),
                ),
                AppSpacing.gapLg,
                Text(
                    t(context, 'Enter Your Current Reading',
                        'اپنی موجودہ ریڈنگ درج کریں'),
                    style: AppTextStyles.headlineLarge.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapSm,
                Text(
                    t(
                        context,
                        'This is the number shown on your physical meter right now.',
                        'یہ وہ نمبر ہے جو ابھی آپ کے میٹر پر نظر آ رہا ہے۔'),
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: AppColors.midGray)),
                AppSpacing.gapXxl,

                // Current reading — large, prominent
                Row(
                  children: [
                    Expanded(
                      child: Text(
                          t(context, 'Current Reading (kWh)',
                              'موجودہ ریڈنگ (یونٹ)'),
                          style: AppTextStyles.titleMedium.copyWith(
                              color: isDark
                                  ? AppColors.nearWhite
                                  : AppColors.nearBlack)),
                    ),
                    TextButton.icon(
                      onPressed:
                          _saving || _ocrLoading ? null : _showPhotoOptions,
                      icon: _ocrLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.photo_camera_rounded, size: 18),
                      label: Text(t(context, 'Photo', 'تصویر')),
                    ),
                  ],
                ),
                AppSpacing.gapSm,
                TextFormField(
                  controller: _currentCtrl,
                  validator: Validators.readingValue,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                  ],
                  style: AppTextStyles.heroNumberSmall.copyWith(
                      color:
                          isDark ? AppColors.nearWhite : AppColors.nearBlack),
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    hintText: '12345',
                    hintStyle:
                        TextStyle(fontSize: 28, color: AppColors.softGray),
                    contentPadding: EdgeInsets.symmetric(vertical: 20),
                  ),
                ),
                AppSpacing.gapXl,

                // Previous reading (optional)
                Text(
                    t(context, 'Previous Reading (optional)',
                        'پچھلی ریڈنگ (اختیاری)'),
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapXs,
                Text(
                    t(context, 'From your last electricity bill, if available.',
                        'اگر موجود ہو تو پچھلے بل سے درج کریں۔'),
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.midGray)),
                AppSpacing.gapSm,
                TextFormField(
                  controller: _previousCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                  ],
                  decoration: const InputDecoration(hintText: 'e.g. 12200'),
                ),
                AppSpacing.gapXl,

                // Date
                Text(t(context, 'Reading Date', 'ریڈنگ کی تاریخ'),
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapSm,
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.charcoal : AppColors.paleGray,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: AppColors.accent, size: 20),
                        AppSpacing.gapHMd,
                        Text(dateStr,
                            style: AppTextStyles.titleMedium.copyWith(
                                color: isDark
                                    ? AppColors.nearWhite
                                    : AppColors.nearBlack)),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapXl,

                // Help text
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.accent, size: 18),
                      AppSpacing.gapHSm,
                      Expanded(
                        child: Text(
                          t(
                              context,
                              'Your meter shows a 5–6 digit number. Enter it exactly as shown (ignore any digits after a decimal point).',
                              'میٹر پر 5 یا 6 ہندسوں کا نمبر ہوتا ہے۔ اسے ویسے ہی درج کریں، decimal کے بعد ہندسوں کو نظرانداز کریں۔'),
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.nearBlack),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapXxl,

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                    AppColors.nearBlack)))
                        : Text(t(context, 'Save & Continue',
                            'محفوظ کریں اور آگے بڑھیں')),
                  ),
                ),
                AppSpacing.gapXxl,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
