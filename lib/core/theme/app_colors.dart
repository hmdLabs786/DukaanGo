import 'package:flutter/material.dart';

/// Material 3 Emerald & Crisp White color palette for DukaanGo.
class AppColors {
  AppColors._();

  // Brand & Primary Emerald
  static const Color primary = Color(0xFF0B8A3A); // Deep vibrant emerald
  static const Color primaryDark = Color(0xFF07682B); // Dark emerald
  static const Color primaryLight = Color(0xFF139A44); // Botanical pattern tint
  static const Color primaryContainer = Color(0xFFE6F3EB); // Soft mint image well
  static const Color sageHeader = Color(0xFFDCECE2); // Soft sage detail header
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF07682B);

  // Accent
  static const Color accent = Color(0xFFF59E0B); // Warm gold star / promo
  static const Color accentContainer = Color(0xFFFEF3C7);
  static const Color onAccentContainer = Color(0xFF78350F);

  // Neutrals & Surfaces (Light)
  static const Color background = Color(0xFFFFFFFF); // Pure white canvas
  static const Color scaffoldBackground = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF4F6F5); // Soft off-white input fill
  static const Color textPrimary = Color(0xFF1A231E); // Crisp dark charcoal
  static const Color textSecondary = Color(0xFF6E7C74); // Muted slate-grey
  static const Color border = Color(0xFFE8EFEA); // Subtle hairline border

  // Neutrals & Surfaces (Dark)
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334155);

  // Semantic
  static const Color success = Color(0xFF0B8A3A);
  static const Color successContainer = Color(0xFFE6F3EB);
  static const Color warning = Color(0xFFD97706);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);
}
