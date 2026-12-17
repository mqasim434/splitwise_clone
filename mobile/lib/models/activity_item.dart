import 'package:splitup_mobile/models/user.dart';

sealed class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.createdAt,
  });

  final String id;
  final DateTime? createdAt;

  factory ActivityItem.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] as String? ?? '').toLowerCase();
    if (type == 'settlement') {
      return SettlementActivity.fromJson(json);
    }
    return ExpenseActivity.fromJson(json);
  }
}

class ExpenseActivity extends ActivityItem {
  const ExpenseActivity({
    required super.id,
    required super.createdAt,
    required this.description,
    required this.amount,
    required this.splitType,
    required this.paidBy,
  });

  final String description;
  final double amount;
  final String splitType;
  final User paidBy;

  factory ExpenseActivity.fromJson(Map<String, dynamic> json) {
    final paidByJson = json['paidBy'];
    return ExpenseActivity(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      description: json['description'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      splitType: json['splitType'] as String? ?? 'equal',
      paidBy: paidByJson is Map
          ? User.fromJson(Map<String, dynamic>.from(paidByJson))
          : User(id: paidByJson?.toString() ?? '', name: '', email: ''),
    );
  }
}

class SettlementActivity extends ActivityItem {
  const SettlementActivity({
    required super.id,
    required super.createdAt,
    required this.amount,
    required this.from,
    required this.to,
  });

  final double amount;
  final User from;
  final User to;

  factory SettlementActivity.fromJson(Map<String, dynamic> json) {
    final fromJson = json['from'];
    final toJson = json['to'];
    return SettlementActivity(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      from: fromJson is Map
          ? User.fromJson(Map<String, dynamic>.from(fromJson))
          : User(id: fromJson?.toString() ?? '', name: '', email: ''),
      to: toJson is Map
          ? User.fromJson(Map<String, dynamic>.from(toJson))
          : User(id: toJson?.toString() ?? '', name: '', email: ''),
    );
  }
}
