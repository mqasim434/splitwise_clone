import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gradients mirrored from SplitUp web (`bg-linear-to-*`).
abstract final class AppGradients {
  /// Auth hero panel — matches SplitUp logo dark green
  static const authHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.brandDark,
      Color(0xFF063528),
      Color(0xFF0A4A36),
    ],
    stops: [0.0, 0.55, 1.0],
  );

  /// Icons / avatars: `from-indigo-500 to-violet-500` (to-br)
  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.indigo500,
      AppColors.violet500,
    ],
  );

  /// Primary buttons: `from-indigo-500 to-violet-500` (to-r)
  static const button = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppColors.indigo500,
      AppColors.violet500,
    ],
  );
}
