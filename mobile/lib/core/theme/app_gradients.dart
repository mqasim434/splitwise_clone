import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gradients mirrored from SplitUp web (`bg-linear-to-*`).
abstract final class AppGradients {
  /// Auth hero panel: `from-indigo-600 via-violet-600 via-60% to-purple-500`
  static const authHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.indigo600,
      AppColors.violet600,
      AppColors.purple500,
    ],
    stops: [0.0, 0.6, 1.0],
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
