import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/models/user.dart';

class AuthResult {
  const AuthResult({required this.user, this.token});

  final User user;
  final String? token;
}

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    return _parseAuthResult(data);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    return _parseAuthResult(data);
  }

  Future<User> me() async {
    final data = await _client.get('/auth/me', auth: true);
    final userJson = data['user'];
    if (userJson is! Map) {
      throw ApiException('Invalid /auth/me response');
    }
    return User.fromJson(Map<String, dynamic>.from(userJson));
  }

  AuthResult _parseAuthResult(Map<String, dynamic> data) {
    final userJson = data['user'];
    if (userJson is! Map) {
      throw ApiException('Invalid auth response');
    }
    return AuthResult(
      user: User.fromJson(Map<String, dynamic>.from(userJson)),
      token: data['token']?.toString(),
    );
  }
}
