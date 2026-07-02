// lib/theme/app_spacing.dart

import 'package:flutter/material.dart';

class AppSpacing {
  AppSpacing._();

  // ── Numeric spacing values ─────────────────────────────────────────────────
  static const double xs   = 4;
  static const double sm   = 8;
  static const double md   = 12;
  static const double lg   = 16;
  static const double xl   = 24;
  static const double xxl  = 32;
  static const double xxxl = 48;

  // ── Page / card padding ───────────────────────────────────────────────────
  static const double pagePadding       = 20;
  static const double cardPadding       = 14;
  static const double cardPaddingLarge  = 20;

  // ── Border radii ──────────────────────────────────────────────────────────
  static const double radiusSm  = 8;
  static const double radiusMd  = 12;
  static const double radiusLg  = 16;
  static const double radiusXl  = 20;
  static const double radiusXxl = 24;

  // ── Gap widgets (vertical) ────────────────────────────────────────────────
  static const SizedBox gapXs  = SizedBox(height: xs);
  static const SizedBox gapSm  = SizedBox(height: sm);
  static const SizedBox gapMd  = SizedBox(height: md);
  static const SizedBox gapLg  = SizedBox(height: lg);
  static const SizedBox gapXl  = SizedBox(height: xl);
  static const SizedBox gapXxl = SizedBox(height: xxl);

  // ── Gap widgets (horizontal) ──────────────────────────────────────────────
  static const SizedBox gapHXs  = SizedBox(width: xs);
  static const SizedBox gapHSm  = SizedBox(width: sm);
  static const SizedBox gapHMd  = SizedBox(width: md);
  static const SizedBox gapHLg  = SizedBox(width: lg);
  static const SizedBox gapHXl  = SizedBox(width: xl);

  // ── Box shadows ───────────────────────────────────────────────────────────
  static final List<BoxShadow> shadowSm = [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.04),
        blurRadius: 8, offset: const Offset(0, 2)),
  ];
  static final List<BoxShadow> shadowMd = [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.08),
        blurRadius: 16, offset: const Offset(0, 4)),
  ];
  static final List<BoxShadow> shadowLg = [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.14),
        blurRadius: 32, offset: const Offset(0, 8)),
  ];
}
