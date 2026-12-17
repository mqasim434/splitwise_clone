String? validateRequired(String? value, {String label = 'This field'}) {
  if (value == null || value.trim().isEmpty) {
    return '$label is required';
  }
  return null;
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email is required';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  if (!ok) return 'Enter a valid email';
  return null;
}

String? validatePassword(String? value, {int minLength = 6}) {
  final password = value ?? '';
  if (password.isEmpty) return 'Password is required';
  if (password.length < minLength) {
    return 'Password must be at least $minLength characters';
  }
  return null;
}

String? validateMoneyAmount(String? value, {double min = 0.01}) {
  final raw = value?.trim() ?? '';
  if (raw.isEmpty) return 'Amount is required';
  final amount = double.tryParse(raw);
  if (amount == null) return 'Enter a valid amount';
  if (amount < min) return 'Enter an amount of at least \$${min.toStringAsFixed(2)}';
  return null;
}
