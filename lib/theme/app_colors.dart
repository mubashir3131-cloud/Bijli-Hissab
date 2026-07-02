// lib/theme/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Accent ─────────────────────────────────────────────────────────────────
  static const Color accent      = Color(0xFFF5A623); // electric amber — the ONE color
  static const Color accentLight = Color(0xFFFFF3D6); // pale amber bg
  static const Color accentDark  = Color(0xFFD4871A); // deeper amber
  static const Color accentDim   = Color(0xFF3D2E0A); // dark mode amber bg

  // ── Neutrals (light mode) ──────────────────────────────────────────────────
  static const Color nearWhite   = Color(0xFFF9FAFB);
  static const Color paleGray    = Color(0xFFF3F4F6);
  static const Color lightGray   = Color(0xFFE5E7EB);
  static const Color softGray    = Color(0xFF9CA3AF);
  static const Color midGray     = Color(0xFF6B7280);
  static const Color darkGray    = Color(0xFF374151);
  static const Color nearBlack   = Color(0xFF111318);

  // ── Surface (light) ───────────────────────────────────────────────────────
  static const Color surfaceLight        = Color(0xFFFFFFFF);
  static const Color backgroundLight     = Color(0xFFF3F4F6);
  static const Color borderLight         = Color(0xFFE5E7EB);

  // ── Neutrals (dark mode) ──────────────────────────────────────────────────
  static const Color charcoal            = Color(0xFF1E2128);
  static const Color surfaceDark         = Color(0xFF272B35);
  static const Color surfaceVariantDark  = Color(0xFF2F3340);
  static const Color backgroundDark      = Color(0xFF111318);
  static const Color borderDark          = Color(0xFF353A45);

  // ── Status Colors (semantic) ───────────────────────────────────────────────
  // Light mode values — dark mode set via ThemeExtension
  static const Color statusGreenLight   = Color(0xFF1E7E3A);
  static const Color statusGreenBgLight = Color(0xFFD4EDDA);
  static const Color statusOrangeLight  = Color(0xFFD4781A);
  static const Color statusOrangeBg     = Color(0xFFFFF3D6);
  static const Color statusRedLight     = Color(0xFFC0392B);
  static const Color statusRedBgLight   = Color(0xFFFFECEC);

  // Dark mode status
  static const Color statusGreenDark    = Color(0xFF4CAF78);
  static const Color statusGreenBgDark  = Color(0xFF1B3A26);
  static const Color statusOrangeDark   = Color(0xFFFF8A3D); // warning orange, distinct from accent
  static const Color statusOrangeBgDark = Color(0xFF3D2E0A);
  static const Color statusRedDark      = Color(0xFFEF5350);
  static const Color statusRedBgDark    = Color(0xFF3A1515);
}
