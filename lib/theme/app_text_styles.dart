// lib/theme/app_text_styles.dart
// Font family is supplied by AppTheme so locale changes can switch English/Urdu globally.

import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Display ───────────────────────────────────────────────────────────────
  // Used for the giant hero number on the dashboard gauge
  static const TextStyle heroNumber = TextStyle(
    fontSize: 72,
    fontWeight: FontWeight.w800,
    letterSpacing: -2,
    height: 1,
  );

  static const TextStyle heroNumberSmall = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
    height: 1.1,
  );

  // Stat numbers (units, Rs amounts in dashboard cards)
  static const TextStyle statNumber = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );

  // ── Headlines ─────────────────────────────────────────────────────────────
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.25,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    height: 1.25,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
  );

  // ── Title ─────────────────────────────────────────────────────────────────
  static const TextStyle titleLarge = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    height: 1.35,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  // ── Body ──────────────────────────────────────────────────────────────────
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // ── Labels ────────────────────────────────────────────────────────────────
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.15,
  );

  // ── Disclaimer ────────────────────────────────────────────────────────────
  static const TextStyle disclaimer = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.midGray,
    fontStyle: FontStyle.italic,
    height: 1.5,
  );

  // ── Urdu-compatible styles ───────────────────────────────────────────────
  // Font files are not bundled here. Production should add an open-license
  // Nastaliq font to assets/fonts and register it in pubspec.yaml. Until then,
  // these styles rely on platform/browser fallback fonts and will not fetch
  // Google Fonts at runtime, preventing Flutter Web startup crashes/offline
  // blank screens.
  static const TextStyle urduDisplay = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.6,
    fontFamilyFallback: ['Noto Nastaliq Urdu', 'Noto Naskh Arabic', 'Jameel Noori Nastaleeq', 'Segoe UI', 'Tahoma', 'Arial'],
  );

  static const TextStyle urduHeadline = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w400,
    height: 1.7,
    fontFamilyFallback: ['Noto Nastaliq Urdu', 'Noto Naskh Arabic', 'Jameel Noori Nastaleeq', 'Segoe UI', 'Tahoma', 'Arial'],
  );

  static const TextStyle urduBody = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.8,
    fontFamilyFallback: ['Noto Nastaliq Urdu', 'Noto Naskh Arabic', 'Jameel Noori Nastaleeq', 'Segoe UI', 'Tahoma', 'Arial'],
  );
}
