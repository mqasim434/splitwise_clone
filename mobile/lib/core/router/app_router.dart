import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:splitup_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:splitup_mobile/features/friends/presentation/screens/friends_screen.dart';
import 'package:splitup_mobile/features/groups/presentation/screens/group_detail_screen.dart';
import 'package:splitup_mobile/features/groups/presentation/screens/groups_screen.dart';
import 'package:splitup_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/shared/widgets/splitup_logo.dart';

GoRouter createAppRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final onSplash = loc == '/splash';

      if (!auth.isInitialized) {
        return onSplash ? null : '/splash';
      }

      final onLogin = loc == '/login';
      final onRegister = loc == '/register';
      final onOnboarding = loc == '/onboarding';
      final onAuth = onLogin || onRegister;

      if (!auth.isAuthenticated) {
        if (onSplash || onOnboarding) return '/login';
        if (!onAuth) return '/login';
        return null;
      }

      if (auth.needsOnboarding) {
        if (!onOnboarding) return '/onboarding';
        return null;
      }

      if (onSplash || onAuth || onOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _BootSplash(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const GroupsScreen(),
      ),
      GoRoute(
        path: '/friends',
        builder: (context, state) => const FriendsScreen(),
      ),
      GoRoute(
        path: '/groups/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return GroupDetailScreen(groupId: id);
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(child: Text('Page not found')),
    ),
  );
}

class _BootSplash extends StatelessWidget {
  const _BootSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.brandDark,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SplitUpLogo.hero(height: 128),
            SizedBox(height: 28),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.brandMint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
