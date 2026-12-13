import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:splitup_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:splitup_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:splitup_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:splitup_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';

GoRouter createAppRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      if (!auth.isInitialized) return null;

      final loc = state.matchedLocation;
      final onLogin = loc == '/login';
      final onRegister = loc == '/register';
      final onOnboarding = loc == '/onboarding';
      final onAuth = onLogin || onRegister;

      if (!auth.isAuthenticated) {
        if (onOnboarding) return '/login';
        if (!onAuth) return '/login';
        return null;
      }

      if (auth.needsOnboarding) {
        if (!onOnboarding) return '/onboarding';
        return null;
      }

      if (onAuth || onOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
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
