import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/app.dart';
import 'package:splitup_mobile/core/api/api_client.dart';
import 'package:splitup_mobile/core/storage/token_storage.dart';
import 'package:splitup_mobile/features/auth/data/auth_api.dart';
import 'package:splitup_mobile/features/friends/data/friends_api.dart';
import 'package:splitup_mobile/features/groups/data/groups_api.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/friends_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage: tokenStorage);
  final authApi = AuthApi(apiClient);
  final groupsApi = GroupsApi(apiClient);
  final friendsApi = FriendsApi(apiClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final auth = AuthProvider(
              authApi: authApi,
              tokenStorage: tokenStorage,
            );
            auth.tryRestoreSession();
            return auth;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => GroupsProvider(groupsApi: groupsApi),
        ),
        ChangeNotifierProvider(
          create: (_) => FriendsProvider(friendsApi: friendsApi),
        ),
      ],
      child: const SplitUpApp(),
    ),
  );
}
