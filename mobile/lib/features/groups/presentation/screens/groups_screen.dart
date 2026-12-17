import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/form_validators.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/friends_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';
import 'package:splitup_mobile/shared/widgets/shimmer/shimmer.dart';
import 'package:splitup_mobile/shared/widgets/splitup_logo.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GroupsProvider>().fetchGroups();
    });
  }

  Future<void> _showCreateGroup() async {
    context.read<GroupsProvider>().clearError();

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => const _CreateGroupSheet(),
    );
  }

  Future<void> _refresh() async {
    await context.read<GroupsProvider>().fetchGroups();
    if (!mounted) return;
    final groups = context.read<GroupsProvider>();
    if (groups.error != null && groups.groups.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(groups.error!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groups = context.watch<GroupsProvider>();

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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SplitUpLogo.mark(height: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Groups', style: AppTextStyles.pageTitle),
                            const SizedBox(height: 4),
                            Text(
                              'Hi ${auth.user?.name.split(' ').first ?? 'there'} — split with your people',
                              style: AppTextStyles.pageSubtitle,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Friends',
                        onPressed: () => context.push('/friends'),
                        icon: const Icon(Icons.people_outline_rounded),
                        color: AppColors.textSecondary,
                      ),
                      IconButton(
                        tooltip: 'Log out',
                        onPressed: () async {
                          context.read<GroupsProvider>().reset();
                          context.read<FriendsProvider>().reset();
                          await context.read<AuthProvider>().logout();
                          if (context.mounted) context.go('/login');
                        },
                        icon: const Icon(Icons.logout_rounded),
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
                      onPressed: _showCreateGroup,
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
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('New group'),
                    ),
                  ),
                ),
              ),
              if (groups.listLoading && groups.groups.isEmpty)
                const SliverToBoxAdapter(child: GroupsListSkeleton())
              else if (groups.error != null && groups.groups.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(groups.error!, style: AppTextStyles.error),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () =>
                              context.read<GroupsProvider>().fetchGroups(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (groups.groups.isEmpty)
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
                            Icons.groups_rounded,
                            color: AppColors.indigo600,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text('No groups yet', style: AppTextStyles.sectionTitle),
                        const SizedBox(height: 6),
                        Text(
                          'Create a group to start splitting expenses',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.pageSubtitle,
                        ),
                        const SizedBox(height: 20),
                        GradientButton(
                          label: 'Create a group',
                          onPressed: _showCreateGroup,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  sliver: SliverList.separated(
                    itemCount: groups.groups.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final group = groups.groups[index];
                      return Material(
                        color: AppColors.surface,
                        borderRadius: AppRadii.lgAll,
                        child: InkWell(
                          borderRadius: AppRadii.lgAll,
                          onTap: () => context.push('/groups/${group.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    gradient: AppGradients.brand,
                                    borderRadius: AppRadii.mdAll,
                                  ),
                                  child: const Icon(
                                    Icons.groups_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        group.name,
                                        style: AppTextStyles.sectionTitle,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${group.members.length} member${group.members.length == 1 ? '' : 's'}',
                                        style: AppTextStyles.muted,
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        height: 28,
                                        child: Stack(
                                          children: [
                                            for (var i = 0;
                                                i < group.members.take(4).length;
                                                i++)
                                              Positioned(
                                                left: i * 18.0,
                                                child: Container(
                                                  width: 28,
                                                  height: 28,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    gradient:
                                                        AppGradients.brand,
                                                    border: Border.all(
                                                      color: Colors.white,
                                                      width: 2,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    initialsOf(
                                                      group.members.elementAt(i).name,
                                                    ),
                                                    style: AppTextStyles.avatar,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),
                          ),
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

class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet();

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _controller = TextEditingController();
  String? _fieldError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(GroupsProvider groups) async {
    FocusScope.of(context).unfocus();
    final error = validateRequired(_controller.text, label: 'Group name');
    setState(() => _fieldError = error);
    if (error != null) return;

    final ok = await groups.createGroup(_controller.text);
    if (ok && mounted) Navigator.pop(context, true);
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
      child: Consumer<GroupsProvider>(
        builder: (context, g, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Create a group', style: AppTextStyles.pageTitle),
              const SizedBox(height: 6),
              Text(
                'Name the people you share expenses with',
                style: AppTextStyles.pageSubtitle,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                enabled: !g.creating,
                decoration: InputDecoration(
                  labelText: 'Group name',
                  hintText: 'Trip to Gothenburg',
                  errorText: _fieldError,
                ),
                onChanged: (_) {
                  if (_fieldError != null) setState(() => _fieldError = null);
                },
                onSubmitted: (_) {
                  if (!g.creating) _submit(g);
                },
              ),
              if (g.error != null) ...[
                const SizedBox(height: 12),
                Text(g.error!, style: AppTextStyles.error),
              ],
              const SizedBox(height: 20),
              GradientButton(
                label: g.creating ? 'Creating...' : 'Create group',
                loading: g.creating,
                onPressed: g.creating ? null : () => _submit(g),
              ),
            ],
          );
        },
      ),
    );
  }
}
