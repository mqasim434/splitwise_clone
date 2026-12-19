import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/models/activity_item.dart';
import 'package:splitup_mobile/models/balance.dart';
import 'package:splitup_mobile/models/expense.dart';
import 'package:splitup_mobile/models/group.dart';

class ExpensesPage {
  const ExpensesPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<Expense> items;
  final String? nextCursor;
  final bool hasMore;
}

class GroupsApi {
  GroupsApi(this._client);

  final ApiClient _client;

  Future<List<Group>> fetchGroups() async {
    final data = await _client.get('/groups', auth: true);
    final list = data['groups'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => Group.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Group> createGroup(String name) async {
    final data = await _client.post(
      '/groups',
      body: {'name': name},
      auth: true,
    );
    final group = data['group'];
    if (group is! Map) throw ApiException('Invalid create group response');
    return Group.fromJson(Map<String, dynamic>.from(group));
  }

  Future<Group> fetchGroup(String groupId) async {
    final data = await _client.get('/groups/$groupId', auth: true);
    final group = data['group'];
    if (group is! Map) throw ApiException('Invalid group response');
    return Group.fromJson(Map<String, dynamic>.from(group));
  }

  Future<Group> addMembers(String groupId, List<String> emails) async {
    final data = await _client.post(
      '/groups/$groupId/members',
      body: {'emails': emails},
      auth: true,
    );
    final group = data['group'];
    if (group is! Map) throw ApiException('Invalid add members response');
    return Group.fromJson(Map<String, dynamic>.from(group));
  }

  Future<ExpensesPage> fetchExpenses(
    String groupId, {
    String? cursor,
    int limit = 5,
  }) async {
    final params = <String, String>{'limit': '$limit'};
    if (cursor != null && cursor.isNotEmpty) {
      params['cursor'] = cursor;
    }
    final query = Uri(queryParameters: params).query;
    final data = await _client.get(
      '/groups/$groupId/expenses?$query',
      auth: true,
    );

    final list = data['items'];
    final items = list is List
        ? list
              .whereType<Map>()
              .map((e) => Expense.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <Expense>[];

    return ExpensesPage(
      items: items,
      nextCursor: data['nextCursor'] as String?,
      hasMore: data['hasMore'] == true,
    );
  }

  Future<Expense> createExpense(ExpenseDraft draft) async {
    final data = await _client.post(
      '/expense',
      body: draft.toJson(),
      auth: true,
    );
    final expense = data['expense'];
    if (expense is! Map) throw ApiException('Invalid create expense response');
    return Expense.fromJson(Map<String, dynamic>.from(expense));
  }

  Future<BalancesResult> fetchBalances(String groupId) async {
    final data = await _client.get('/groups/$groupId/balances', auth: true);
    return BalancesResult.fromJson(data);
  }

  Future<void> createSettlement({
    required String groupId,
    required String toUserId,
    required double amount,
  }) async {
    await _client.post(
      '/settlement',
      body: {'group': groupId, 'to': toUserId, 'amount': amount},
      auth: true,
    );
  }

  Future<List<ActivityItem>> fetchActivity(String groupId) async {
    final data = await _client.get('/groups/$groupId/activity', auth: true);
    final list = data['activity'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => ActivityItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
