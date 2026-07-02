// lib/theme/app_theme.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_spacing.dart';

// ── Status Colors Extension ────────────────────────────────────────────────────
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  final Color green, greenBg, orange, orangeBg, red, redBg;

  const StatusColors({
    required this.green,
    required this.greenBg,
    required this.orange,
    required this.orangeBg,
    required this.red,
    required this.redBg,
  });

  @override
  StatusColors copyWith({
    Color? green, Color? greenBg, Color? orange, Color? orangeBg,
    Color? red, Color? redBg,
  }) => StatusColors(
    green: green ?? this.green,
    greenBg: greenBg ?? this.greenBg,
    orange: orange ?? this.orange,
    orangeBg: orangeBg ?? this.orangeBg,
    red: red ?? this.red,
    redBg: redBg ?? this.redBg,
  );

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      green:    Color.lerp(green,    other.green,    t)!,
      greenBg:  Color.lerp(greenBg,  other.greenBg,  t)!,
      orange:   Color.lerp(orange,   other.orange,   t)!,
      orangeBg: Color.lerp(orangeBg, other.orangeBg, t)!,
      red:      Color.lerp(red,      other.red,      t)!,
      redBg:    Color.lerp(redBg,    other.redBg,    t)!,
    );
  }

  static const light = StatusColors(
    green:    AppColors.statusGreenLight,
    greenBg:  AppColors.statusGreenBgLight,
    orange:   AppColors.statusOrangeLight,
    orangeBg: AppColors.statusOrangeBg,
    red:      AppColors.statusRedLight,
    redBg:    AppColors.statusRedBgLight,
  );

  static const dark = StatusColors(
    green:    AppColors.statusGreenDark,
    greenBg:  AppColors.statusGreenBgDark,
    orange:   AppColors.statusOrangeDark,
    orangeBg: AppColors.statusOrangeBgDark,
    red:      AppColors.statusRedDark,
    redBg:    AppColors.statusRedBgDark,
  );
}

// Convenient extension for accessing status colors from context
extension StatusColorsX on BuildContext {
  StatusColors get statusColors =>
      Theme.of(this).extension<StatusColors>()!;
}

// ── Theme Builder ──────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => lightThemeFor(const Locale('en'));
  static ThemeData get darkTheme => darkThemeFor(const Locale('en'));

  static ThemeData lightThemeFor(Locale locale) =>
      _build(Brightness.light, locale);

  static ThemeData darkThemeFor(Locale locale) =>
      _build(Brightness.dark, locale);

  static ThemeData _build(Brightness brightness, Locale locale) {
    final isDark = brightness == Brightness.dark;

    final bg      = isDark ? AppColors.backgroundDark  : AppColors.backgroundLight;
    final surface = isDark ? AppColors.surfaceDark      : AppColors.surfaceLight;
    final onSurf  = isDark ? AppColors.nearWhite        : AppColors.nearBlack;
    final border  = isDark ? AppColors.borderDark       : AppColors.borderLight;
    final isUrdu = locale.languageCode == 'ur';
    final appFontFamily = isUrdu ? 'Segoe UI' : null;
    final appTextTheme = _textTheme(onSurf, isUrdu: isUrdu);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary:          AppColors.accent,
      onPrimary:        AppColors.nearBlack,
      secondary:        AppColors.accentDark,
      onSecondary:      AppColors.nearBlack,
      surface:          surface,
      onSurface:        onSurf,
      error:            AppColors.statusRedLight,
      onError:          Colors.white,
      outlineVariant:   border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,

      // ── Typography ───────────────────────────────────────────────────────
      textTheme: appTextTheme,
      fontFamily: appFontFamily,

      // ── App Bar ──────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: onSurf,
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: onSurf),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: onSurf),
      ),

      // ── Elevated Button ──────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.nearBlack,
          disabledBackgroundColor: AppColors.lightGray,
          disabledForegroundColor: AppColors.midGray,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: AppTextStyles.labelLarge.copyWith(
              fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // ── Outlined Button ───────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? AppColors.nearWhite : AppColors.nearBlack,
          side: BorderSide(color: border, width: 1.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: AppTextStyles.labelLarge.copyWith(fontSize: 15),
        ),
      ),

      // ── Text Button ───────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: AppTextStyles.labelLarge.copyWith(fontSize: 14),
        ),
      ),

      // ── Input Decoration ─────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.charcoal : AppColors.paleGray,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.softGray),
        labelStyle: AppTextStyles.labelMedium.copyWith(color: AppColors.midGray),
        floatingLabelStyle: AppTextStyles.labelMedium.copyWith(color: AppColors.accent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.statusRedLight),
        ),
      ),

      // ── Card ─────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(color: border),
        ),
      ),

      // ── Chip ─────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.charcoal : AppColors.paleGray,
        selectedColor: AppColors.accentLight,
        labelStyle: AppTextStyles.labelMedium.copyWith(color: onSurf),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),

      // ── Divider ───────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),

      // ── Tab Bar ───────────────────────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.accent,
        unselectedLabelColor: AppColors.midGray,
        indicatorColor: AppColors.accent,
        indicatorSize: TabBarIndicatorSize.label,
      ),

      // ── Bottom Nav ────────────────────────────────────────────────────────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.midGray,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),

      // ── Theme Extensions ──────────────────────────────────────────────────
      extensions: [
        isDark ? StatusColors.dark : StatusColors.light,
      ],
    );
  }

  static TextTheme _textTheme(Color onSurface, {required bool isUrdu}) {
    final fallback = isUrdu
        ? const ['Noto Nastaliq Urdu', 'Noto Naskh Arabic', 'Jameel Noori Nastaleeq', 'Segoe UI', 'Tahoma', 'Arial', 'sans-serif']
        : const ['Inter', 'Roboto', 'Arial', 'sans-serif'];

    TextStyle withFallback(TextStyle style, Color color) => style.copyWith(
          color: color,
          fontFamilyFallback: fallback,
        );

    return TextTheme(
      displayLarge: withFallback(AppTextStyles.heroNumber, onSurface),
      headlineLarge: withFallback(AppTextStyles.headlineLarge, onSurface),
      headlineMedium: withFallback(AppTextStyles.headlineMedium, onSurface),
      headlineSmall: withFallback(AppTextStyles.headlineSmall, onSurface),
      titleLarge: withFallback(AppTextStyles.titleLarge, onSurface),
      titleMedium: withFallback(AppTextStyles.titleMedium, onSurface),
      bodyLarge: withFallback(AppTextStyles.bodyLarge, onSurface),
      bodyMedium: withFallback(AppTextStyles.bodyMedium, onSurface),
      bodySmall: withFallback(AppTextStyles.bodySmall, AppColors.midGray),
      labelLarge: withFallback(AppTextStyles.labelLarge, onSurface),
      labelMedium: withFallback(AppTextStyles.labelMedium, AppColors.midGray),
      labelSmall: withFallback(AppTextStyles.labelSmall, AppColors.midGray),
    );
  }
}
