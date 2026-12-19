import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';
import 'package:splitup_mobile/shared/widgets/splitup_logo.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageController = PageController();
  late final AnimationController _floatController;
  int _index = 0;
  double _page = 0;
  bool _finishing = false;

  static const _pages = [
    _OnboardingPageData(
      eyebrow: '01  ·  TRACK',
      title: 'Every shared cost,\nin one place',
      body:
          'Trips, rent, dinners — log expenses as they happen and keep a clean history everyone can trust.',
      visual: _OnboardingVisual.track,
    ),
    _OnboardingPageData(
      eyebrow: '02  ·  SPLIT',
      title: 'Fair splits\nwithout the drama',
      body:
          'Equal or custom shares. Everyone sees exactly what they owe — no spreadsheets, no guesswork.',
      visual: _OnboardingVisual.split,
    ),
    _OnboardingPageData(
      eyebrow: '03  ·  SETTLE',
      title: 'Settle up with\nfewer payments',
      body:
          'We simplify balances so you can pay friends back cleanly and stay friends.',
      visual: _OnboardingVisual.settle,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
    _pageController.addListener(() {
      setState(() => _page = _pageController.page ?? _index.toDouble());
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      await context.read<AuthProvider>().completeOnboarding();
      if (!mounted) return;
      await context.read<GroupsProvider>().fetchGroups();
      if (mounted) context.go('/');
    } catch (_) {
      if (!mounted) return;
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not finish onboarding. Try again.'),
        ),
      );
    }
  }

  void _next() {
    if (_finishing) return;
    if (_index >= _pages.length - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          Expanded(
            flex: 11,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: AppGradients.authHero,
                    ),
                    child: CustomPaint(
                      painter: _OrbitPainter(progress: _floatController),
                    ),
                  ),
                ),
                Positioned(
                  top: topInset + 8,
                  left: 20,
                  right: 12,
                  child: Row(
                    children: [
                      const SplitUpLogo.mark(height: 36),
                      const Spacer(),
                      if (!isLast)
                        TextButton(
                          onPressed: _finishing ? null : _finish,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textOnBrand,
                          ),
                          child: Text(
                            'Skip',
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.textOnBrand.withValues(
                                alpha: 0.9,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  top: topInset + 64,
                  left: 28,
                  right: 28,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (_index + 1) / _pages.length,
                      minHeight: 4,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                ),
                Positioned.fill(
                  top: topInset + 88,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemBuilder: (context, i) {
                      final delta = (_page - i).abs().clamp(0.0, 1.0);
                      return AnimatedBuilder(
                        animation: _floatController,
                        builder: (context, child) {
                          final bob =
                              math.sin(_floatController.value * math.pi) * 8;
                          return Transform.translate(
                            offset: Offset(0, bob * (1 - delta * 0.5)),
                            child: Opacity(
                              opacity: (1 - delta * 0.45).clamp(0.4, 1),
                              child: Transform.scale(
                                scale: 1 - delta * 0.06,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: _VisualStage(visual: _pages[i].visual),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 9,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1A312E81),
                    blurRadius: 32,
                    offset: Offset(0, -8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.08),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(_index),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _pages[_index].eyebrow,
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.brandLink,
                                letterSpacing: 1.2,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _pages[_index].title,
                              style: AppTextStyles.pageTitle.copyWith(
                                fontSize: 28,
                                height: 1.15,
                                letterSpacing: -0.8,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _pages[_index].body,
                              style: AppTextStyles.pageSubtitle.copyWith(
                                fontSize: 15,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(_pages.length, (i) {
                        final active = i == _index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: EdgeInsets.only(
                            right: i == _pages.length - 1 ? 0 : 8,
                          ),
                          height: 8,
                          width: active ? 28 : 8,
                          decoration: BoxDecoration(
                            gradient: active ? AppGradients.button : null,
                            color: active ? null : AppColors.indigo200,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: GradientButton(
                            label: _finishing
                                ? 'Starting...'
                                : isLast
                                ? 'Get started'
                                : 'Continue',
                            loading: _finishing && isLast,
                            onPressed: _finishing ? null : _next,
                          ),
                        ),
                        if (!isLast) ...[
                          const SizedBox(width: 12),
                          Material(
                            color: AppColors.indigo50,
                            borderRadius: AppRadii.mdAll,
                            child: InkWell(
                              onTap: _finishing ? null : _next,
                              borderRadius: AppRadii.mdAll,
                              child: const SizedBox(
                                width: 52,
                                height: 52,
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.indigo600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _OnboardingVisual { track, split, settle }

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.visual,
  });

  final String eyebrow;
  final String title;
  final String body;
  final _OnboardingVisual visual;
}

class _VisualStage extends StatelessWidget {
  const _VisualStage({required this.visual});

  final _OnboardingVisual visual;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: switch (visual) {
        _OnboardingVisual.track => const _TrackVisual(),
        _OnboardingVisual.split => const _SplitVisual(),
        _OnboardingVisual.settle => const _SettleVisual(),
      },
    );
  }
}

class _TrackVisual extends StatelessWidget {
  const _TrackVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 12,
          right: 8,
          child: _GlassChip(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Live sync',
                  style: AppTextStyles.bodySm.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.15),
          child: _WhiteCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ExpenseRow(
                  icon: Icons.flight_takeoff_rounded,
                  soft: AppColors.positiveSoft,
                  iconColor: AppColors.positive,
                  title: 'Trip to Gothenburg',
                  subtitle: '4 members',
                  amount: '+\$85',
                  amountColor: AppColors.positive,
                ),
                const Divider(height: 1, color: AppColors.divider),
                _ExpenseRow(
                  icon: Icons.home_rounded,
                  soft: AppColors.negativeSoft,
                  iconColor: AppColors.negative,
                  title: 'Flat 12',
                  subtitle: '3 members',
                  amount: '-\$40',
                  amountColor: AppColors.negative,
                ),
                const Divider(height: 1, color: AppColors.divider),
                _ExpenseRow(
                  icon: Icons.restaurant_rounded,
                  soft: AppColors.indigo50,
                  iconColor: AppColors.indigo600,
                  title: 'Dinner at Noma',
                  subtitle: 'You paid',
                  amount: '+\$62',
                  amountColor: AppColors.positive,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          bottom: 28,
          child: Transform.rotate(
            angle: -0.08,
            child: _AccentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'This week',
                    style: AppTextStyles.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$214',
                    style: AppTextStyles.brand.copyWith(fontSize: 26),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SplitVisual extends StatelessWidget {
  const _SplitVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: const Alignment(0, -0.05),
          child: _WhiteCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekend cabin', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 4),
                Text('Split equally · 4 people', style: AppTextStyles.muted),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _AvatarStack(),
                    const Spacer(),
                    Text(
                      '\$48',
                      style: AppTextStyles.pageTitle.copyWith(fontSize: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                    value: 0.75,
                    minHeight: 8,
                    backgroundColor: AppColors.indigo50,
                    valueColor: AlwaysStoppedAnimation(AppColors.indigo500),
                  ),
                ),
                const SizedBox(height: 8),
                Text('3 of 4 settled', style: AppTextStyles.muted),
              ],
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 20,
          child: Transform.rotate(
            angle: 0.06,
            child: _AccentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Your share',
                    style: AppTextStyles.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  Text(
                    '\$48.00',
                    style: AppTextStyles.brand.copyWith(fontSize: 22),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 4,
          bottom: 24,
          child: _GlassChip(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Fair by default',
                  style: AppTextStyles.bodySm.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettleVisual extends StatelessWidget {
  const _SettleVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 8,
          child: _AccentCard(
            wide: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settled this month',
                  style: AppTextStyles.bodySm.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$1,240',
                  style: AppTextStyles.brand.copyWith(fontSize: 34),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.55),
          child: _WhiteCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SettleRow(from: 'Alex', to: 'you', amount: '\$32'),
                const SizedBox(height: 12),
                _SettleRow(from: 'Sam', to: 'Jordan', amount: '\$18'),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.positiveSoft,
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Text(
                    '2 payments instead of 6',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.positive,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.xlAll,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AccentCard extends StatelessWidget {
  const _AccentCard({required this.child, this.wide = false});

  final Widget child;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: wide ? MediaQuery.sizeOf(context).width * 0.72 : null,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.brandAccent,
        borderRadius: AppRadii.xlAll,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _GlassChip extends StatelessWidget {
  const _GlassChip({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: child,
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({
    required this.icon,
    required this.soft,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
  });

  final IconData icon;
  final Color soft;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: AppRadii.smAll,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.sectionTitle.copyWith(fontSize: 14),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.muted.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: AppTextStyles.sectionTitle.copyWith(color: amountColor),
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const initials = ['A', 'S', 'J', 'Q'];

    return SizedBox(
      width: 108,
      height: 36,
      child: Stack(
        children: [
          for (var i = 0; i < initials.length; i++)
            Positioned(
              left: i * 22.0,
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.brand,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  initials[i],
                  style: AppTextStyles.avatar.copyWith(fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SettleRow extends StatelessWidget {
  const _SettleRow({
    required this.from,
    required this.to,
    required this.amount,
  });

  final String from;
  final String to;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MiniAvatar(label: from[0]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$from → $to',
            style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          amount,
          style: AppTextStyles.sectionTitle.copyWith(
            color: AppColors.indigo600,
          ),
        ),
      ],
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.brand,
      ),
      child: Text(label, style: AppTextStyles.avatar),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.progress}) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.12);

    final t = progress.value;
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * (0.2 + t * 0.03)),
      size.width * 0.28,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * (0.55 - t * 0.02)),
      size.width * 0.22,
      paint,
    );

    final glow = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.18),
      40 + t * 8,
      glow,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) => true;
}
