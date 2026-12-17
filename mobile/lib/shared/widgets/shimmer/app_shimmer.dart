import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';

/// Production shimmer wrapper — use this everywhere instead of raw [Shimmer].
///
/// Wrap any skeleton made of [ShimmerBone] widgets:
/// ```dart
/// AppShimmer(
///   child: Column(children: [ShimmerBone(height: 16), ...]),
/// )
/// ```
class AppShimmer extends StatelessWidget {
  const AppShimmer({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  static const Duration period = Duration(milliseconds: 1300);

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      period: period,
      direction: ShimmerDirection.ltr,
      child: child,
    );
  }
}
