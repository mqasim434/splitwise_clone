String formatMoney(num amount) {
  final value = amount.toDouble();
  final fixed = value.toStringAsFixed(2);
  if (fixed.endsWith('.00')) {
    return '\$${value.toStringAsFixed(0)}';
  }
  return '\$$fixed';
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}
