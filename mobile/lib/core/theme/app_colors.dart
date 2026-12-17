import 'package:flutter/material.dart';

/// Design tokens mirrored from the SplitUp web app.
abstract final class AppColors {
  // Brand / indigo–violet scale (Tailwind)
  static const indigo50 = Color(0xFFEEF2FF);
  static const indigo200 = Color(0xFFC7D2FE);
  static const indigo500 = Color(0xFF6366F1);
  static const indigo600 = Color(0xFF4F46E5);
  static const indigo700 = Color(0xFF4338CA);

  static const violet500 = Color(0xFF8B5CF6);
  static const violet600 = Color(0xFF7C3AED);

  static const purple500 = Color(0xFFA855F7);

  /// Auth logo chip `#7769EB`
  static const brandIcon = Color(0xFF7769EB);

  /// Auth preview card `#A56CF4`
  static const brandAccent = Color(0xFFA56CF4);

  /// Links / emphasis `#6063F0`
  static const brandLink = Color(0xFF6063F0);

  /// SplitUp logo background (dark forest green)
  static const brandDark = Color(0xFF012117);

  /// SplitUp logo mint accent
  static const brandMint = Color(0xFF84E893);

  // Surfaces
  static const background = Color(0xFFF4F5FB);
  static const surface = Color(0xFFFFFFFF);
  static const inputFill = Color(0xFFF8F9FD);
  static const overlay = Color(0x660F172A); // slate-900 @ 40%

  // Text
  static const textPrimary = Color(0xFF0F172A); // slate-900
  static const textSecondary = Color(0xFF64748B); // slate-500
  static const textMuted = Color(0xFF94A3B8); // slate-400
  static const textOnBrand = Color(0xFFFFFFFF);

  // Borders
  static const border = Color(0xFFE2E8F0); // slate-200
  static const borderStrong = Color(0xFF64748B); // input border
  static const divider = Color(0xFFEDEFF6);

  // Semantic
  static const positive = Color(0xFF0CB87F);
  static const positiveSoft = Color(0xFFE6FBF3);
  static const negative = Color(0xFFF43F5E);
  static const negativeSoft = Color(0xFFFFE9EE);
  static const error = Color(0xFFF43F5E); // rose-500
  static const errorSoft = Color(0xFFFFF1F2); // rose-50
  static const errorStrong = Color(0xFFE11D48); // rose-600

  // Nav / chrome
  static const navInactive = Color(0xFF94A3B8);
  static const navActive = indigo600;
  static const navActiveBg = indigo50;

  // Shimmer (neutral — not brand-tinted)
  static const shimmerBase = Color(0xFFE8EAF2);
  static const shimmerHighlight = Color(0xFFF7F8FC);
  static const shimmerBone = Color(0xFFFFFFFF);
}
