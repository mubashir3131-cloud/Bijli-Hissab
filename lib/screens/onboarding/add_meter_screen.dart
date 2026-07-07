// lib/screens/onboarding/add_meter_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';
import '../../models/meter_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_spacing.dart';
import '../../core/constants/route_names.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/simple_locale.dart';

class AddMeterScreen extends ConsumerStatefulWidget {
  final bool isSetup;
  const AddMeterScreen({super.key, this.isSetup = true});

  @override
  ConsumerState<AddMeterScreen> createState() => _AddMeterScreenState();
}

class _AddMeterScreenState extends ConsumerState<AddMeterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cycleCtrl = TextEditingController(text: '1');
  final _customFocus = FocusNode();
  String _type = AppConstants.meterTypeHome;
  String _disco = 'LESCO';
  String _category = AppConstants.categoryProtected;
  int _cycleDay = 1;
  bool _saving = false;

  static const _meterTypes = [
    _TypeOption(
        type: AppConstants.meterTypeHome,
        label: 'Home',
        icon: Icons.home_rounded),
    _TypeOption(
        type: AppConstants.meterTypeShop,
        label: 'Shop',
        icon: Icons.store_rounded),
    _TypeOption(
        type: AppConstants.meterTypeOffice,
        label: 'Office',
        icon: Icons.business_rounded),
    _TypeOption(
        type: AppConstants.meterTypeCustom,
        label: 'Custom',
        icon: Icons.edit_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = 'Home Meter';
    _cycleCtrl.text = _cycleDay.toString();
  }

  static const _categories = [
    _CatOption(
      category: AppConstants.categoryLifeline,
      label: 'Lifeline',
      desc: 'Up to 100 units/month',
      dotColor: Color(0xFF1E7E3A),
    ),
    _CatOption(
      category: AppConstants.categoryProtected,
      label: 'Protected',
      desc: 'Up to 200 units/month',
      dotColor: AppColors.accent,
    ),
    _CatOption(
      category: AppConstants.categoryNonProtected,
      label: 'Non-Protected',
      desc: 'Above 200 units/month',
      dotColor: Color(0xFFC0392B),
    ),
  ];

  String _meterTypeLabel(BuildContext context, String type, String fallback) {
    switch (type) {
      case AppConstants.meterTypeHome:
        return t(context, 'Home', 'گھر');
      case AppConstants.meterTypeShop:
        return t(context, 'Shop', 'دکان');
      case AppConstants.meterTypeOffice:
        return t(context, 'Office', 'دفتر');
      case AppConstants.meterTypeCustom:
        return t(context, 'Custom', 'کسٹم');
      default:
        return fallback;
    }
  }

  void _selectType(String type) {
    setState(() {
      _type = type;
      if (type == AppConstants.meterTypeCustom) {
        _nameCtrl.clear();
      } else if (_nameCtrl.text.trim().isEmpty ||
          _nameCtrl.text.trim() == 'Home Meter') {
        _nameCtrl.text = switch (type) {
          AppConstants.meterTypeShop => 'Shop Meter',
          AppConstants.meterTypeOffice => 'Office Meter',
          _ => 'Home Meter',
        };
      }
    });
    if (type == AppConstants.meterTypeCustom) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _customFocus.requestFocus());
    }
  }

  void _setCycleDay(int day) {
    final safeDay = day.clamp(1, 28).toInt();
    setState(() {
      _cycleDay = safeDay;
      _cycleCtrl.text = safeDay.toString();
    });
  }

  void _applyManualCycleDay(String value) {
    final parsed = int.tryParse(value);
    if (parsed == null) return;
    _setCycleDay(parsed);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final meter = MeterModel(
        id: '',
        name: _nameCtrl.text.trim(),
        type: _type,
        icon: _type,
        color: '#F5A623',
        disco: _disco,
        tariffCategory: _category,
        billingCycleStartDay: _cycleDay,
        createdAt: DateTime.now(),
      );
      final newId = await ref.read(meterRepositoryProvider).addMeter(meter);
      if (!mounted) return;
      context.go(Routes.firstReadingSetup, extra: newId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cycleCtrl.dispose();
    _customFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: widget.isSetup
          ? null
          : AppBar(
              title: Text(t(context, 'Add Meter', 'میٹر شامل کریں')),
              backgroundColor: Colors.transparent),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.isSetup) ...[
                  AppSpacing.gapLg,
                  Text(t(context, 'Set Up Your Meter', 'اپنا میٹر سیٹ کریں'),
                      style: AppTextStyles.headlineLarge.copyWith(
                          color: isDark
                              ? AppColors.nearWhite
                              : AppColors.nearBlack)),
                  AppSpacing.gapSm,
                  Text(
                      t(context, 'You can change these settings later.',
                          'آپ یہ سیٹنگز بعد میں تبدیل کر سکتے ہیں۔'),
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.midGray)),
                  AppSpacing.gapXl,
                ],

                // 1. Meter Name
                Text(t(context, 'Meter Name', 'میٹر کا نام'),
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapSm,
                TextFormField(
                  controller: _nameCtrl,
                  validator: Validators.meterName,
                  focusNode: _type == AppConstants.meterTypeCustom
                      ? _customFocus
                      : null,
                  decoration: InputDecoration(
                      hintText: t(context, 'e.g. Home, Shop, Office',
                          'مثلاً گھر، دکان، دفتر')),
                ),
                AppSpacing.gapXl,

                // 2. Type
                Text(t(context, 'Meter Type', 'میٹر کی قسم'),
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapSm,
                Wrap(
                  spacing: AppSpacing.sm,
                  children: _meterTypes.map((opt) {
                    final sel = _type == opt.type;
                    return ChoiceChip(
                      label:
                          Text(_meterTypeLabel(context, opt.type, opt.label)),
                      avatar: Icon(opt.icon,
                          size: 16,
                          color: sel ? AppColors.nearBlack : AppColors.midGray),
                      selected: sel,
                      selectedColor: AppColors.accentLight,
                      onSelected: (_) => _selectType(opt.type),
                    );
                  }).toList(),
                ),
                AppSpacing.gapXl,

                // 3. DISCO
                Text(
                    t(context, 'Select Your DISCO',
                        'اپنی بجلی کمپنی منتخب کریں'),
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapSm,
                DropdownButtonFormField<String>(
                  initialValue: _disco,
                  decoration: const InputDecoration(
                      hintText: 'Your electricity company'),
                  items: AppConstants.discoList
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setState(() => _disco = v!),
                ),
                AppSpacing.gapXl,

                // 4. Category
                Text(t(context, 'Consumer Category', 'صارف کیٹیگری'),
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapXs,
                Text(
                    t(context, 'Not sure? Most city households are Protected.',
                        'اگر یقین نہیں تو زیادہ تر گھریلو صارفین Protected ہوتے ہیں۔'),
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.midGray)),
                AppSpacing.gapSm,
                ..._categories.map((cat) {
                  final sel = _category == cat.category;
                  return GestureDetector(
                    onTap: () => setState(() => _category = cat.category),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: sel
                            ? (isDark
                                ? AppColors.accentDim
                                : AppColors.accentLight)
                            : (isDark
                                ? AppColors.surfaceDark
                                : AppColors.surfaceLight),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: sel
                              ? AppColors.accent
                              : (isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: cat.dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          AppSpacing.gapHMd,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(cat.label,
                                  style: AppTextStyles.titleMedium.copyWith(
                                      color: isDark
                                          ? AppColors.nearWhite
                                          : AppColors.nearBlack)),
                              Text(cat.desc,
                                  style: AppTextStyles.bodySmall
                                      .copyWith(color: AppColors.midGray)),
                            ],
                          ),
                          const Spacer(),
                          if (sel)
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.accent, size: 20),
                        ],
                      ),
                    ),
                  );
                }),
                AppSpacing.gapXl,

                // 5. Billing Cycle Day
                Text(
                    t(context, 'Billing Cycle Start Day',
                        'بلنگ سائیکل شروع ہونے کا دن'),
                    style: AppTextStyles.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.nearWhite
                            : AppColors.nearBlack)),
                AppSpacing.gapSm,
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppColors.accent,
                      onPressed: _cycleDay > 1
                          ? () => _setCycleDay(_cycleDay - 1)
                          : null,
                    ),
                    SizedBox(
                      width: 92,
                      child: TextFormField(
                        controller: _cycleCtrl,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(counterText: ''),
                        maxLength: 2,
                        onChanged: _applyManualCycleDay,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppColors.accent,
                      onPressed: _cycleDay < 28
                          ? () => _setCycleDay(_cycleDay + 1)
                          : null,
                    ),
                    AppSpacing.gapHMd,
                    Expanded(
                      child: Text(
                        t(
                            context,
                            'of each month. You can type this manually too.',
                            'ہر ماہ کی تاریخ۔ آپ اسے خود بھی لکھ سکتے ہیں۔'),
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.midGray),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapXxl,

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(Routes.testMeter),
                    icon: const Icon(Icons.science_rounded),
                    label: Text(t(
                        context,
                        'Test a previous bill without saving',
                        'محفوظ کیے بغیر پچھلا بل ٹیسٹ کریں')),
                  ),
                ),
                AppSpacing.gapMd,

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
                        : Text(t(context, 'Add Meter', 'میٹر شامل کریں')),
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

class _TypeOption {
  final String type, label;
  final IconData icon;
  const _TypeOption(
      {required this.type, required this.label, required this.icon});
}

class _CatOption {
  final String category, label, desc;
  final Color dotColor;
  const _CatOption(
      {required this.category,
      required this.label,
      required this.desc,
      required this.dotColor});
}
