/// Matches web: always two decimal places (`$12.00`, `$12.50`).
String formatMoney(num amount) {
  return '\$${amount.toDouble().toStringAsFixed(2)}';
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}
