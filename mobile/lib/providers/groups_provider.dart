import 'package:flutter/widgets.dart';
import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/features/groups/data/groups_api.dart';
import 'package:splitup_mobile/models/activity_item.dart';
import 'package:splitup_mobile/models/balance.dart';
import 'package:splitup_mobile/models/expense.dart';
import 'package:splitup_mobile/models/group.dart';

class GroupsProvider extends ChangeNotifier {
  GroupsProvider({required GroupsApi groupsApi}) : _api = groupsApi;

  final GroupsApi _api;

  List<Group> groups = [];
  Group? currentGroup;
  List<Expense> currentExpenses = [];
  String? expensesNextCursor;
  bool expensesHasMore = false;
  bool expensesLoadingMore = false;
  List<BalanceRow> balances = [];
  List<SimplifiedTransfer> simplified = [];
  List<ActivityItem> activity = [];

  bool listLoading = false;
  bool detailLoading = false;
  bool balancesLoading = false;
  bool activityLoading = false;
  bool creating = false;
  bool addingMember = false;
  bool creatingExpense = false;
  bool settling = false;
  String? error;
  String? balancesError;
  String? activityError;
  String? loadingGroupId;
  int _detailRequestId = 0;
  int _balancesRequestId = 0;
  int _activityRequestId = 0;

  Future<void> fetchGroups() async {
    listLoading = true;
    error = null;
    notifyListeners();
    try {
      groups = await _api.fetchGroups();
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load groups';
    } finally {
      listLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createGroup(String name) async {
    creating = true;
    error = null;
    notifyListeners();
    try {
      final group = await _api.createGroup(name.trim());
      groups = [group, ...groups];
      creating = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      creating = false;
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Failed to create group';
      creating = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadGroupDetail(String groupId) async {
    final requestId = ++_detailRequestId;
    loadingGroupId = groupId;
    currentGroup = null;
    currentExpenses = [];
    expensesNextCursor = null;
    expensesHasMore = false;
    expensesLoadingMore = false;
    balances = [];
    simplified = [];
    activity = [];
    balancesError = null;
    activityError = null;
    detailLoading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.fetchGroup(groupId),
        _api.fetchExpenses(groupId),
      ]);
      if (requestId != _detailRequestId) return;
      currentGroup = results[0] as Group;
      final page = results[1] as ExpensesPage;
      currentExpenses = page.items;
      expensesNextCursor = page.nextCursor;
      expensesHasMore = page.hasMore;
    } on ApiException catch (e) {
      if (requestId != _detailRequestId) return;
      error = e.message;
      currentGroup = null;
      currentExpenses = [];
      expensesNextCursor = null;
      expensesHasMore = false;
      expensesLoadingMore = false;
    } catch (_) {
      if (requestId != _detailRequestId) return;
      error = 'Failed to load group';
      currentGroup = null;
      currentExpenses = [];
      expensesNextCursor = null;
      expensesHasMore = false;
      expensesLoadingMore = false;
    } finally {
      if (requestId == _detailRequestId) {
        detailLoading = false;
        loadingGroupId = null;
        notifyListeners();
      }
    }
  }

  Future<void> loadMoreExpenses(String groupId) async {
    if (expensesLoadingMore || !expensesHasMore) return;
    final cursor = expensesNextCursor;
    if (cursor == null || cursor.isEmpty) return;
    if (currentGroup?.id != groupId) return;

    final requestId = _detailRequestId;
    expensesLoadingMore = true;
    error = null;
    notifyListeners();
    try {
      final page = await _api.fetchExpenses(groupId, cursor: cursor);
      if (requestId != _detailRequestId) return;
      final existingIds = currentExpenses.map((e) => e.id).toSet();
      currentExpenses = [
        ...currentExpenses,
        ...page.items.where((e) => !existingIds.contains(e.id)),
      ];
      expensesNextCursor = page.nextCursor;
      expensesHasMore = page.hasMore;
    } on ApiException catch (e) {
      if (requestId != _detailRequestId) return;
      error = e.message;
    } catch (_) {
      if (requestId != _detailRequestId) return;
      error = 'Failed to load more expenses';
    } finally {
      if (requestId == _detailRequestId) {
        expensesLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadBalances(String groupId) async {
    final requestId = ++_balancesRequestId;
    balancesLoading = true;
    balancesError = null;
    notifyListeners();
    try {
      final result = await _api.fetchBalances(groupId);
      if (requestId != _balancesRequestId) return;
      balances = result.balances;
      simplified = result.simplified;
    } on ApiException catch (e) {
      if (requestId != _balancesRequestId) return;
      balancesError = e.message;
    } catch (_) {
      if (requestId != _balancesRequestId) return;
      balancesError = 'Failed to load balances';
    } finally {
      if (requestId == _balancesRequestId) {
        balancesLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadActivity(String groupId) async {
    final requestId = ++_activityRequestId;
    activityLoading = true;
    activityError = null;
    notifyListeners();
    try {
      final items = await _api.fetchActivity(groupId);
      if (requestId != _activityRequestId) return;
      activity = items;
    } on ApiException catch (e) {
      if (requestId != _activityRequestId) return;
      activityError = e.message;
    } catch (_) {
      if (requestId != _activityRequestId) return;
      activityError = 'Failed to load activity';
    } finally {
      if (requestId == _activityRequestId) {
        activityLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> createSettlement({
    required String groupId,
    required String toUserId,
    required double amount,
  }) async {
    settling = true;
    balancesError = null;
    notifyListeners();
    try {
      await _api.createSettlement(
        groupId: groupId,
        toUserId: toUserId,
        amount: amount,
      );
      settling = false;
      notifyListeners();
      await Future.wait([
        loadBalances(groupId),
        loadActivity(groupId),
      ]);
      return true;
    } on ApiException catch (e) {
      balancesError = e.message;
      settling = false;
      notifyListeners();
      return false;
    } catch (_) {
      balancesError = 'Failed to record payment';
      settling = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addMembers(String groupId, List<String> emails) async {
    addingMember = true;
    error = null;
    notifyListeners();
    try {
      final group = await _api.addMembers(groupId, emails);
      currentGroup = group;
      final i = groups.indexWhere((g) => g.id == group.id);
      if (i != -1) {
        groups = [...groups]..[i] = group;
      }
      addingMember = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      addingMember = false;
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Failed to add member';
      addingMember = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createExpense(ExpenseDraft draft) async {
    creatingExpense = true;
    error = null;
    notifyListeners();
    try {
      final expense = await _api.createExpense(draft);
      currentExpenses = [expense, ...currentExpenses];
      creatingExpense = false;
      notifyListeners();
      // Balances/activity are stale after a new expense.
      balances = [];
      simplified = [];
      activity = [];
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      creatingExpense = false;
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Failed to add expense';
      creatingExpense = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  void clearBalancesError() {
    if (balancesError == null) return;
    balancesError = null;
    notifyListeners();
  }

  void clearCurrent() {
    _detailRequestId++;
    _balancesRequestId++;
    _activityRequestId++;
    currentGroup = null;
    currentExpenses = [];
    expensesNextCursor = null;
    expensesHasMore = false;
    expensesLoadingMore = false;
    balances = [];
    simplified = [];
    activity = [];
    detailLoading = false;
    balancesLoading = false;
    activityLoading = false;
    loadingGroupId = null;
    error = null;
    balancesError = null;
    activityError = null;
    notifyListeners();
  }

  void reset() {
    clearCurrent();
    groups = [];
    listLoading = false;
    creating = false;
    addingMember = false;
    creatingExpense = false;
    settling = false;
    notifyListeners();
  }
}
