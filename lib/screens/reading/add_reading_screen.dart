// lib/screens/reading/add_reading_screen.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/providers.dart';
import '../../logic/calculation_engine.dart';
import '../../services/meter_ocr_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/simple_locale.dart';

class AddReadingScreen extends ConsumerStatefulWidget {
  final String meterId;
  const AddReadingScreen({super.key, required this.meterId});

  @override
  ConsumerState<AddReadingScreen> createState() => _AddReadingScreenState();
}

class _AddReadingScreenState extends ConsumerState<AddReadingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _readingCtrl = TextEditingController();
  DateTime _readingDate = DateTime.now();
  final bool _loading = false;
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
                Theme.of(ctx).colorScheme.copyWith(primary: AppColors.accent)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _readingDate = picked);
  }

  Future<void> _preview(double? prevReading) async {
    if (!_formKey.currentState!.validate()) return;
    final current = double.tryParse(_readingCtrl.text.trim());
    if (current == null) return;

    final validation = validateReading(
      currentReading: current,
      previousReading: prevReading,
      daysSinceLast: prevReading != null ? 30 : 1,
    );

    if (validation == ReadingValidationResult.rolloverOrReplacement) {
      final confirmed = await _showRolloverDialog(current, prevReading!);
      if (!confirmed || !mounted) return;
      _goToConfirmation(current, prevReading, isMeterReplacement: true);
      return;
    }

    if (validation == ReadingValidationResult.duplicate) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A reading for today already exists.')),
      );
      return;
    }

    if (validation == ReadingValidationResult.impossiblyHigh) {
      final proceed = await _showHighReadingDialog();
      if (!proceed || !mounted) return;
    }

    _goToConfirmation(current, prevReading, isMeterReplacement: false);
  }

  void _goToConfirmation(double current, double? prev,
      {required bool isMeterReplacement}) {
    context.push(Routes.readingConfirmation, extra: {
      'meterId': widget.meterId,
      'currentReading': current,
      'previousReading': prev,
      'readingDate': _readingDate,
      'isMeterReplacement': isMeterReplacement,
    });
  }

  Future<bool> _showRolloverDialog(double current, double previous) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Meter Replaced or Rolled Over?'),
            content: Text(
              'Your new reading (${current.toStringAsFixed(0)}) is lower than the previous reading (${previous.toStringAsFixed(0)}).\n\nHas the meter been replaced, or did it roll over from 9999?',
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Go Back & Correct')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Yes, Meter Replaced')),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _showHighReadingDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Unusually High Reading'),
            content: const Text(
                'This reading implies an unusually high daily usage. Are you sure the reading is correct?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Go Back')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Yes, Continue')),
            ],
          ),
        ) ??
        false;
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
      _readingCtrl.value = TextEditingValue(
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

  @override
  void dispose() {
    _readingCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final latestReadingAsync = ref.watch(latestReadingProvider(widget.meterId));
    final dateStr =
        '${_readingDate.day} / ${_readingDate.month} / ${_readingDate.year}';

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Add New Reading'),
        backgroundColor: Colors.transparent,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Previous reading info
              latestReadingAsync.when(
                loading: () => const SizedBox(height: 60),
                error: (_, __) => const SizedBox(),
                data: (prev) {
                  if (prev == null) return const SizedBox();
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceVariantDark
                          : AppColors.paleGray,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.history_rounded,
                            color: AppColors.midGray, size: 18),
                        AppSpacing.gapHSm,
                        Expanded(
                          child: Text(
                            'Previous: ${prev.readingValue.toStringAsFixed(0)} units on ${prev.readingDate.day}/${prev.readingDate.month}/${prev.readingDate.year}',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.midGray),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              AppSpacing.gapXl,

              // Main reading input
              Row(
                children: [
                  Expanded(
                    child: Text(
                        t(context, 'Current Reading (kWh)',
                            'موجودہ ریڈنگ (یونٹ)'),
                        style: AppTextStyles.headlineSmall.copyWith(
                            color: isDark
                                ? AppColors.nearWhite
                                : AppColors.nearBlack)),
                  ),
                  TextButton.icon(
                    onPressed:
                        _loading || _ocrLoading ? null : _showPhotoOptions,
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
                controller: _readingCtrl,
                validator: Validators.readingValue,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                ],
                style: AppTextStyles.heroNumberSmall.copyWith(
                    color: isDark ? AppColors.nearWhite : AppColors.nearBlack),
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: '12345',
                  hintStyle: TextStyle(fontSize: 32, color: AppColors.softGray),
                  contentPadding: EdgeInsets.symmetric(vertical: 24),
                ),
                autofocus: true,
              ),
              AppSpacing.gapXl,

              // Date picker
              Text('Reading Date',
                  style: AppTextStyles.titleMedium.copyWith(
                      color:
                          isDark ? AppColors.nearWhite : AppColors.nearBlack)),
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
                      const Spacer(),
                      const Icon(Icons.edit_rounded,
                          color: AppColors.midGray, size: 18),
                    ],
                  ),
                ),
              ),
              AppSpacing.gapXxl,

              latestReadingAsync.when(
                loading: () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed: null, child: const Text('Preview Bill →')),
                ),
                error: (_, __) => const SizedBox(),
                data: (prev) => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        _loading ? null : () => _preview(prev?.readingValue),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Preview Bill →'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
