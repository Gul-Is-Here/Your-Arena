import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  AppColors — single source of truth for the design system
///
///  Dark-first palette:
///    Background  : Deep navy   #0A0F1E
///    Primary     : Emerald     #00C896
///    Accent      : Orange      #FF6B35
/// ─────────────────────────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color primary   = Color(0xFF00C896);
  static const Color accent    = Color(0xFFFF6B35);
  static const Color warning   = Color(0xFFFFB800);
  static const Color error     = Color(0xFFFF4D4D);
  static const Color success   = Color(0xFF00C896);
  static const Color info      = Color(0xFF4DA6FF);

  // ── Dark backgrounds ───────────────────────────────────────────────────────
  static const Color darkBg       = Color(0xFF0A0F1E);
  static const Color darkSurface  = Color(0xFF111827);
  static const Color darkCard     = Color(0xFF1A2236);
  static const Color darkCardAlt  = Color(0xFF1E2A40);
  static const Color darkNavBar   = Color(0xFF111827);
  static const Color darkBorder   = Color(0xFF2A3548);

  // ── Text ───────────────────────────────────────────────────────────────────
  static const Color darkTextPrimary   = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0BEC5);
  static const Color darkTextHint      = Color(0xFF607D8B);

  // ── Gradients ──────────────────────────────────────────────────────────────
  static const LinearGradient darkBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0F1E), Color(0xFF111827)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C896), Color(0xFF00A67E)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B35), Color(0xFFE85520)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC0A0F1E)],
  );

  // ── Overlay ────────────────────────────────────────────────────────────────
  static const Color overlay30 = Color(0x4D000000);
  static const Color overlay60 = Color(0x99000000);
}
