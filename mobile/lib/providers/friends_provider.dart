import 'package:flutter/widgets.dart';
import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/features/friends/data/friends_api.dart';
import 'package:splitup_mobile/models/user.dart';

class FriendsProvider extends ChangeNotifier {
  FriendsProvider({required FriendsApi friendsApi}) : _api = friendsApi;

  final FriendsApi _api;

  List<User> friends = [];
  bool loading = false;
  bool adding = false;
  String? error;

  Future<void> fetchFriends() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      friends = await _api.fetchFriends();
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load friends';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> addFriend(String email) async {
    adding = true;
    error = null;
    notifyListeners();
    try {
      await _api.addFriend(email);
      await _api.fetchFriends().then((list) => friends = list);
      adding = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      adding = false;
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Failed to add friend';
      adding = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  void reset() {
    friends = [];
    loading = false;
    adding = false;
    error = null;
    notifyListeners();
  }
}
