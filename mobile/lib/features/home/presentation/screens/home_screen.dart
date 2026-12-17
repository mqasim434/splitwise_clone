import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Day 12 placeholder — Day 13 home is [GroupsScreen] at `/`.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go('/');
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
