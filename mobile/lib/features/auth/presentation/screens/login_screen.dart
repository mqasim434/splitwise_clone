import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/form_validators.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/auth_field.dart';
import 'package:splitup_mobile/shared/widgets/auth_hero_header.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted || !ok) return;

    await context.read<GroupsProvider>().fetchGroups();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeroHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 40, 28, 24),
                child: Form(
                  key: _formKey,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Welcome back', style: AppTextStyles.pageTitle),
                        const SizedBox(height: 6),
                        Text(
                          'Log in to see who owes what',
                          style: AppTextStyles.pageSubtitle,
                        ),
                        const SizedBox(height: 28),
                        AuthField(
                          label: 'Email',
                          controller: _emailController,
                          hint: 'you@example.com',
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          enabled: !auth.isLoading,
                          validator: validateEmail,
                        ),
                        const SizedBox(height: 14),
                        AuthField(
                          label: 'Password',
                          controller: _passwordController,
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          enabled: !auth.isLoading,
                          validator: (v) => validateRequired(v, label: 'Password'),
                          onSubmitted: (_) => _handleLogin(),
                          suffix: IconButton(
                            onPressed: auth.isLoading
                                ? null
                                : () {
                                    setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    );
                                  },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (auth.error != null) ...[
                          const SizedBox(height: 12),
                          Text(auth.error!, style: AppTextStyles.error),
                        ],
                        const SizedBox(height: 20),
                        GradientButton(
                          label: auth.isLoading ? 'Logging in...' : 'Log in',
                          onPressed: auth.isLoading ? null : _handleLogin,
                          loading: auth.isLoading,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('New here?', style: AppTextStyles.bodySm),
                            TextButton(
                              onPressed: auth.isLoading
                                  ? null
                                  : () {
                                      auth.clearError();
                                      context.push('/register');
                                    },
                              child: Text(
                                'Create an account',
                                style: AppTextStyles.link,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
