import 'package:flutter/material.dart';
import 'package:splitup_mobile/core/theme/brand_assets.dart';

/// Official SplitUp mark from [BrandAssets.logo].
class SplitUpLogo extends StatelessWidget {
  const SplitUpLogo({
    super.key,
    this.height = 40,
    this.width,
    this.borderRadius = 10,
  });

  /// Compact mark for app bars / headers.
  const SplitUpLogo.mark({super.key, this.height = 36})
      : width = null,
        borderRadius = 8;

  /// Larger mark for splash / hero — no extra rounding (logo already has its own).
  const SplitUpLogo.hero({super.key, this.height = 120})
      : width = null,
        borderRadius = 0;

  final double height;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      BrandAssets.logo,
      height: height,
      width: width ?? height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'SplitUp',
    );

    if (borderRadius <= 0) return image;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );
  }
}
