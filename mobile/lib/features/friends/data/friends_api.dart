import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/models/user.dart';

class FriendsApi {
  FriendsApi(this._client);

  final ApiClient _client;

  Future<List<User>> fetchFriends() async {
    final data = await _client.get('/friends', auth: true);
    final list = data['friends'];
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> addFriend(String email) async {
    await _client.post(
      '/friends',
      body: {'email': email.trim().toLowerCase()},
      auth: true,
    );
  }
}
