import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/app.dart';
import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/core/storage/onboarding_storage.dart';
import 'package:splitup_mobile/core/storage/token_storage.dart';
import 'package:splitup_mobile/features/auth/data/auth_api.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final onboardingStorage = OnboardingStorage();
  final apiClient = ApiClient(tokenStorage: tokenStorage);
  final authApi = AuthApi(apiClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final auth = AuthProvider(
              authApi: authApi,
              tokenStorage: tokenStorage,
              onboardingStorage: onboardingStorage,
            );
            auth.tryRestoreSession();
            return auth;
          },
        ),
      ],
      child: const SplitUpApp(),
    ),
  );
}
