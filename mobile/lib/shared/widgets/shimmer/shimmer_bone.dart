import 'package:flutter/material.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';

/// Single shimmer placeholder block. Must sit under [AppShimmer].
class ShimmerBone extends StatelessWidget {
  const ShimmerBone({
    super.key,
    this.width,
    this.height = 14,
    this.radius = AppRadii.sm,
    this.margin,
  });

  /// Circle avatar / icon placeholder.
  const ShimmerBone.circle({
    super.key,
    double size = 40,
    this.margin,
  })  : width = size,
        height = size,
        radius = 999;

  /// Full-width line of text.
  const ShimmerBone.line({
    super.key,
    this.width,
    this.height = 14,
    this.margin,
  }) : radius = AppRadii.sm;

  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: AppColors.shimmerBone,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Card-shaped surface that holds bones. Keeps skeletons aligned with real cards.
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: child,
    );
  }
}
