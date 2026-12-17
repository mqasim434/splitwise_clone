import 'package:flutter/widgets.dart';
import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/core/storage/token_storage.dart';
import 'package:splitup_mobile/features/auth/data/auth_api.dart';
import 'package:splitup_mobile/models/user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthApi authApi,
    required TokenStorage tokenStorage,
  })  : _authApi = authApi,
        _tokenStorage = tokenStorage;

  final AuthApi _authApi;
  final TokenStorage _tokenStorage;

  User? user;
  bool isLoading = false;
  bool isInitialized = false;
  String? error;

  /// Set only in-memory after a successful register in this session.
  /// Never restored from disk — login must never land on onboarding.
  bool showOnboarding = false;

  bool get isAuthenticated => user != null;

  bool get needsOnboarding => isAuthenticated && showOnboarding;

  Future<void> tryRestoreSession() async {
    try {
      final token = await _tokenStorage
          .read()
          .timeout(const Duration(seconds: 1), onTimeout: () => null);

      if (token != null && token.isNotEmpty) {
        try {
          user = await _authApi.me().timeout(const Duration(seconds: 3));
        } on ApiException catch (e) {
          if (e.statusCode == 401) {
            await _tokenStorage.clear();
          }
          user = null;
        } catch (_) {
          user = null;
        }
      }
    } catch (_) {
      user = null;
    } finally {
      showOnboarding = false;
      isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    return _runAuth(() async {
      final result = await _authApi.login(email: email, password: password);
      await _applyAuthResult(result);
      showOnboarding = false;
    });
  }

  Future<bool> register(String name, String email, String password) async {
    return _runAuth(() async {
      final result = await _authApi.register(
        name: name,
        email: email,
        password: password,
      );
      if (result.token != null && result.token!.isNotEmpty) {
        await _applyAuthResult(result);
      } else {
        final loginResult = await _authApi.login(
          email: email,
          password: password,
        );
        await _applyAuthResult(loginResult);
      }
      showOnboarding = true;
    });
  }

  Future<void> completeOnboarding() async {
    showOnboarding = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
    user = null;
    showOnboarding = false;
    error = null;
    notifyListeners();
  }

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  Future<void> _applyAuthResult(AuthResult result) async {
    if (result.token != null && result.token!.isNotEmpty) {
      try {
        await _tokenStorage.save(result.token!);
      } catch (_) {
        throw ApiException(
          'Could not save session. Restart the app and try again.',
        );
      }
    }
    user = result.user;
  }

  Future<bool> _runAuth(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      isLoading = false;
      notifyListeners();
      return isAuthenticated;
    } on ApiException catch (e) {
      error = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
