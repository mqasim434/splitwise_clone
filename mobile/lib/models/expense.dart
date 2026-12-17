import 'package:splitup_mobile/models/user.dart';

enum SplitType { equal, exact, percentage }

extension SplitTypeX on SplitType {
  String get apiValue => name;
}

class ExpenseSplit {
  const ExpenseSplit({required this.user, required this.amount});

  final User user;
  final double amount;

  factory ExpenseSplit.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return ExpenseSplit(
      user: userJson is Map
          ? User.fromJson(Map<String, dynamic>.from(userJson))
          : User(id: userJson?.toString() ?? '', name: '', email: ''),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Expense {
  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.paidBy,
    required this.groupId,
    required this.splitType,
    required this.splits,
    this.createdAt,
  });

  final String id;
  final String description;
  final double amount;
  final User paidBy;
  final String groupId;
  final SplitType splitType;
  final List<ExpenseSplit> splits;
  final DateTime? createdAt;

  factory Expense.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'];
    final paidByJson = json['paidBy'];
    final group = json['group'];
    final splitRaw = (json['splitType'] as String? ?? 'equal').toLowerCase();

    final splitsJson = json['splits'];
    final splits = <ExpenseSplit>[];
    if (splitsJson is List) {
      for (final s in splitsJson) {
        if (s is Map) {
          splits.add(ExpenseSplit.fromJson(Map<String, dynamic>.from(s)));
        }
      }
    }

    return Expense(
      id: rawId?.toString() ?? '',
      description: json['description'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paidBy: paidByJson is Map
          ? User.fromJson(Map<String, dynamic>.from(paidByJson))
          : User(id: paidByJson?.toString() ?? '', name: '', email: ''),
      groupId: group is Map
          ? (group['_id'] ?? group['id'])?.toString() ?? ''
          : group?.toString() ?? '',
      splitType: SplitType.values.firstWhere(
        (e) => e.name == splitRaw,
        orElse: () => SplitType.equal,
      ),
      splits: splits,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class ExpenseDraft {
  const ExpenseDraft({
    required this.description,
    required this.amount,
    required this.groupId,
    required this.paidBy,
    required this.splitType,
    this.participants = const [],
    this.exactSplits = const [],
    this.percentSplits = const [],
  });

  final String description;
  final double amount;
  final String groupId;
  final String paidBy;
  final SplitType splitType;
  final List<String> participants;
  final List<({String user, double amount})> exactSplits;
  final List<({String user, double percentage})> percentSplits;

  Map<String, dynamic> toJson() {
    final base = <String, dynamic>{
      'description': description,
      'amount': amount,
      'groupId': groupId,
      'paidBy': paidBy,
      'splitType': splitType.apiValue,
    };

    switch (splitType) {
      case SplitType.equal:
        base['participants'] = participants;
      case SplitType.exact:
        base['splits'] = exactSplits
            .map((s) => {'user': s.user, 'amount': s.amount})
            .toList();
      case SplitType.percentage:
        base['splits'] = percentSplits
            .map((s) => {'user': s.user, 'percentage': s.percentage})
            .toList();
    }
    return base;
  }
}
