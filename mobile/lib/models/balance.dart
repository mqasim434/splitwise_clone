import 'package:splitup_mobile/models/user.dart';

class BalanceRow {
  const BalanceRow({required this.user, required this.amount});

  final User user;

  /// Positive = gets back; negative = owes.
  final double amount;

  factory BalanceRow.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return BalanceRow(
      user: userJson is Map
          ? User.fromJson(Map<String, dynamic>.from(userJson))
          : User(id: userJson?.toString() ?? '', name: '', email: ''),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SimplifiedTransfer {
  const SimplifiedTransfer({
    required this.from,
    required this.to,
    required this.amount,
  });

  final User from;
  final User to;
  final double amount;

  factory SimplifiedTransfer.fromJson(Map<String, dynamic> json) {
    final fromJson = json['from'];
    final toJson = json['to'];
    return SimplifiedTransfer(
      from: fromJson is Map
          ? User.fromJson(Map<String, dynamic>.from(fromJson))
          : User(id: fromJson?.toString() ?? '', name: '', email: ''),
      to: toJson is Map
          ? User.fromJson(Map<String, dynamic>.from(toJson))
          : User(id: toJson?.toString() ?? '', name: '', email: ''),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class BalancesResult {
  const BalancesResult({
    required this.balances,
    required this.simplified,
  });

  final List<BalanceRow> balances;
  final List<SimplifiedTransfer> simplified;

  factory BalancesResult.fromJson(Map<String, dynamic> json) {
    final balancesJson = json['balances'];
    final simplifiedJson = json['simplified'];
    return BalancesResult(
      balances: balancesJson is List
          ? balancesJson
              .whereType<Map>()
              .map((e) => BalanceRow.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      simplified: simplifiedJson is List
          ? simplifiedJson
              .whereType<Map>()
              .map(
                (e) => SimplifiedTransfer.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
          : const [],
    );
  }
}
