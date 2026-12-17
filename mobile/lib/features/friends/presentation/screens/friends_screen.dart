import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/form_validators.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/providers/friends_provider.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';
import 'package:splitup_mobile/shared/widgets/shimmer/shimmer.dart';
import 'package:splitup_mobile/shared/widgets/splitup_logo.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FriendsProvider>().fetchFriends();
    });
  }

  Future<void> _showAddFriend() async {
    context.read<FriendsProvider>().clearError();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _AddFriendSheet(),
    );
  }

  Future<void> _refresh() async {
    await context.read<FriendsProvider>().fetchFriends();
    if (!mounted) return;
    final friends = context.read<FriendsProvider>();
    if (friends.error != null && friends.friends.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friends.error!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final friends = context.watch<FriendsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.indigo600,
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Row(
                    children: [
                      const SplitUpLogo.mark(height: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Friends', style: AppTextStyles.pageTitle),
                            const SizedBox(height: 4),
                            Text(
                              'People from shared groups and friends you add',
                              style: AppTextStyles.pageSubtitle,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Groups',
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.groups_rounded),
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: _showAddFriend,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.indigo600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      icon: const Icon(Icons.person_add_alt_1, size: 20),
                      label: const Text('Add friend'),
                    ),
                  ),
                ),
              ),
              if (friends.loading && friends.friends.isEmpty)
                const SliverToBoxAdapter(child: _FriendsSkeleton())
              else if (friends.error != null && friends.friends.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(friends.error!, style: AppTextStyles.error),
                        TextButton(
                          onPressed: () => context
                              .read<FriendsProvider>()
                              .fetchFriends(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (friends.friends.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.indigo50,
                            borderRadius: AppRadii.lgAll,
                          ),
                          child: const Icon(
                            Icons.people_outline_rounded,
                            color: AppColors.indigo600,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text('No friends yet', style: AppTextStyles.sectionTitle),
                        const SizedBox(height: 6),
                        Text(
                          'Add someone by email or share a group with them',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.pageSubtitle,
                        ),
                        const SizedBox(height: 20),
                        GradientButton(
                          label: 'Add a friend',
                          onPressed: _showAddFriend,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  sliver: SliverList.separated(
                    itemCount: friends.friends.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final friend = friends.friends[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadii.lgAll,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppGradients.brand,
                              ),
                              child: Text(
                                initialsOf(friend.name),
                                style: AppTextStyles.avatar,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    friend.name,
                                    style: AppTextStyles.sectionTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    friend.email,
                                    style: AppTextStyles.muted,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddFriendSheet extends StatefulWidget {
  const _AddFriendSheet();

  @override
  State<_AddFriendSheet> createState() => _AddFriendSheetState();
}

class _AddFriendSheetState extends State<_AddFriendSheet> {
  final _controller = TextEditingController();
  String? _fieldError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(FriendsProvider friends) async {
    FocusScope.of(context).unfocus();
    final error = validateEmail(_controller.text);
    setState(() => _fieldError = error);
    if (error != null) return;

    final email = _controller.text.trim().toLowerCase();
    final ok = await friends.addFriend(email);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Consumer<FriendsProvider>(
        builder: (context, f, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add a friend', style: AppTextStyles.pageTitle),
              const SizedBox(height: 6),
              Text(
                'They must already have a SplitUp account',
                style: AppTextStyles.pageSubtitle,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.emailAddress,
                autofocus: true,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.done,
                enabled: !f.adding,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'friend@example.com',
                  errorText: _fieldError,
                ),
                onChanged: (_) {
                  if (_fieldError != null) setState(() => _fieldError = null);
                },
                onSubmitted: (_) {
                  if (!f.adding) _submit(f);
                },
              ),
              if (f.error != null) ...[
                const SizedBox(height: 12),
                Text(f.error!, style: AppTextStyles.error),
              ],
              const SizedBox(height: 20),
              GradientButton(
                label: f.adding ? 'Adding...' : 'Add friend',
                loading: f.adding,
                onPressed: f.adding ? null : () => _submit(f),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FriendsSkeleton extends StatelessWidget {
  const _FriendsSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              ShimmerCard(
                padding: const EdgeInsets.all(14),
                child: const Row(
                  children: [
                    ShimmerBone.circle(size: 44),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBone(width: 120, height: 14),
                          SizedBox(height: 8),
                          ShimmerBone(width: 160, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
