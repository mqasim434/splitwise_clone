import 'package:flutter/material.dart';

/// Corner radii mirrored from Tailwind rounded-* usage on web.
abstract final class AppRadii {
  static const sm = 8.0; // rounded-lg
  static const md = 12.0; // rounded-xl
  static const lg = 16.0; // rounded-2xl
  static const xl = 24.0; // rounded-3xl
  static const xxl = 32.0; // rounded-4xl

  static const smAll = BorderRadius.all(Radius.circular(sm));
  static const mdAll = BorderRadius.all(Radius.circular(md));
  static const lgAll = BorderRadius.all(Radius.circular(lg));
  static const xlAll = BorderRadius.all(Radius.circular(xl));

  /// Auth hero bottom curve on mobile (`rounded-b-4xl`)
  static const authHeroBottom = BorderRadius.vertical(
    bottom: Radius.circular(xxl),
  );
}
