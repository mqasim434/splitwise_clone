import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/router/app_router.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';

class SplitUpApp extends StatefulWidget {
  const SplitUpApp({super.key});

  @override
  State<SplitUpApp> createState() => _SplitUpAppState();
}

class _SplitUpAppState extends State<SplitUpApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(context.read<AuthProvider>());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SplitUp',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
