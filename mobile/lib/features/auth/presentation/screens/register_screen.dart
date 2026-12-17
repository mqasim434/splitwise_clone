import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/form_validators.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/shared/widgets/auth_field.dart';
import 'package:splitup_mobile/shared/widgets/auth_hero_header.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    if (ok) context.go('/onboarding');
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
                        Text(
                          'Welcome to SplitUp',
                          style: AppTextStyles.pageTitle,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Create an account',
                          style: AppTextStyles.pageSubtitle,
                        ),
                        const SizedBox(height: 28),
                        AuthField(
                          label: 'Name',
                          controller: _nameController,
                          hint: 'Your full name',
                          icon: Icons.person_outline,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          enabled: !auth.isLoading,
                          validator: (v) => validateRequired(v, label: 'Name'),
                        ),
                        const SizedBox(height: 14),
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
                          hint: 'At least 6 characters',
                          icon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          enabled: !auth.isLoading,
                          validator: validatePassword,
                          onSubmitted: (_) => _handleRegister(),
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
                          label: auth.isLoading
                              ? 'Creating account...'
                              : 'Sign up',
                          onPressed: auth.isLoading ? null : _handleRegister,
                          loading: auth.isLoading,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
                              style: AppTextStyles.bodySm,
                            ),
                            TextButton(
                              onPressed: auth.isLoading
                                  ? null
                                  : () {
                                      auth.clearError();
                                      context.go('/login');
                                    },
                              child: Text('Log in', style: AppTextStyles.link),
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
