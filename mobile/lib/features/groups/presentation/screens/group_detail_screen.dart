import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/form_validators.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/features/groups/presentation/widgets/activity_tab.dart';
import 'package:splitup_mobile/features/groups/presentation/widgets/add_expense_sheet.dart';
import 'package:splitup_mobile/features/groups/presentation/widgets/balances_tab.dart';
import 'package:splitup_mobile/features/groups/presentation/widgets/expense_detail_sheet.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';
import 'package:splitup_mobile/shared/widgets/shimmer/shimmer.dart';

class GroupDetailScreen extends StatefulWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GroupsProvider>().loadGroupDetail(widget.groupId);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _goBackToGroups() {
    context.read<GroupsProvider>().clearCurrent();
    context.go('/');
  }

  Future<void> _showAddMember() async {
    context.read<GroupsProvider>().clearError();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _AddMemberSheet(groupId: widget.groupId),
    );
  }

  Future<void> _showAddExpense() async {
    final group = context.read<GroupsProvider>().currentGroup;
    if (group == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => AddExpenseSheet(group: group),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.watch<GroupsProvider>();
    final auth = context.watch<AuthProvider>();
    final group = groups.currentGroup;
    final isMatchingGroup = group != null && group.id == widget.groupId;
    final showShimmer = groups.detailLoading ||
        (group != null && group.id != widget.groupId) ||
        (group == null && groups.error == null);
    final isCreator = isMatchingGroup && group.createdById == auth.user?.id;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: showShimmer
            ? const GroupDetailSkeleton()
            : groups.error != null && !isMatchingGroup
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(groups.error!, style: AppTextStyles.error),
                          TextButton(
                            onPressed: () => context
                                .read<GroupsProvider>()
                                .loadGroupDetail(widget.groupId),
                            child: const Text('Retry'),
                          ),
                          TextButton(
                            onPressed: _goBackToGroups,
                            child: const Text('Back to groups'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: _goBackToGroups,
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                ),
                                label: const Text('Groups'),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppRadii.lgAll,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        alignment: Alignment.center,
                                        decoration: const BoxDecoration(
                                          gradient: AppGradients.brand,
                                          borderRadius: AppRadii.mdAll,
                                        ),
                                        child: const Icon(
                                          Icons.groups_rounded,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              group!.name,
                                              style: AppTextStyles.pageTitle
                                                  .copyWith(fontSize: 22),
                                            ),
                                            Text(
                                              '${group.members.length} members',
                                              style: AppTextStyles.muted,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final m in group.members)
                                        Chip(
                                          avatar: CircleAvatar(
                                            backgroundColor:
                                                AppColors.indigo500,
                                            child: Text(
                                              initialsOf(m.name),
                                              style: AppTextStyles.avatar,
                                            ),
                                          ),
                                          label: Text(m.name),
                                          backgroundColor: AppColors.indigo50,
                                          side: BorderSide.none,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GradientButton(
                                          label: 'Add expense',
                                          onPressed: _showAddExpense,
                                        ),
                                      ),
                                      if (isCreator) ...[
                                        const SizedBox(width: 10),
                                        OutlinedButton(
                                          onPressed: _showAddMember,
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 14,
                                            ),
                                            shape:
                                                const RoundedRectangleBorder(
                                              borderRadius: AppRadii.mdAll,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.person_add_alt_1,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            TabBar(
                              controller: _tabs,
                              labelColor: AppColors.indigo600,
                              unselectedLabelColor: AppColors.textMuted,
                              indicatorColor: AppColors.indigo600,
                              labelStyle: AppTextStyles.label.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              tabs: const [
                                Tab(text: 'Expenses'),
                                Tab(text: 'Balances'),
                                Tab(text: 'Activity'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tabs,
                          children: [
                            _ExpensesTab(
                              groupId: widget.groupId,
                              onAddExpense: _showAddExpense,
                            ),
                            BalancesTab(groupId: widget.groupId),
                            ActivityTab(groupId: widget.groupId),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _ExpensesTab extends StatelessWidget {
  const _ExpensesTab({
    required this.groupId,
    required this.onAddExpense,
  });

  final String groupId;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    final groups = context.watch<GroupsProvider>();

    return RefreshIndicator(
      color: AppColors.indigo600,
      onRefresh: () =>
          context.read<GroupsProvider>().loadGroupDetail(groupId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          if (groups.currentExpenses.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.lgAll,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.indigo600,
                  ),
                  const SizedBox(height: 10),
                  Text('No expenses yet', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: 4),
                  Text(
                    'Add the first expense to start splitting',
                    style: AppTextStyles.muted,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  GradientButton(
                    label: 'Add expense',
                    onPressed: onAddExpense,
                  ),
                ],
              ),
            )
          else
            ...groups.currentExpenses.map((expense) {
              final when = expense.createdAt != null
                  ? DateFormat('MMM d · h:mm a')
                      .format(expense.createdAt!.toLocal())
                  : null;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: AppRadii.lgAll,
                  child: InkWell(
                    borderRadius: AppRadii.lgAll,
                    onTap: () => ExpenseDetailSheet.show(context, expense),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.indigo50,
                              borderRadius: AppRadii.mdAll,
                            ),
                            child: const Icon(
                              Icons.receipt_long_rounded,
                              color: AppColors.indigo600,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  expense.description,
                                  style: AppTextStyles.sectionTitle
                                      .copyWith(fontSize: 15),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Paid by ${expense.paidBy.name} · ${expense.splitType.name}',
                                  style: AppTextStyles.muted
                                      .copyWith(fontSize: 12),
                                ),
                                if (when != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    when,
                                    style: AppTextStyles.muted
                                        .copyWith(fontSize: 11),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Text(
                            formatMoney(expense.amount),
                            style: AppTextStyles.sectionTitle,
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          if (groups.currentExpenses.isNotEmpty && groups.expensesHasMore) ...[
            const SizedBox(height: 8),
            GradientButton(
              label: groups.expensesLoadingMore ? 'Loading...' : 'Load more',
              loading: groups.expensesLoadingMore,
              onPressed: groups.expensesLoadingMore
                  ? null
                  : () => context
                      .read<GroupsProvider>()
                      .loadMoreExpenses(groupId),
            ),
          ],
          if (groups.currentExpenses.isNotEmpty &&
              groups.error != null &&
              !groups.expensesLoadingMore) ...[
            const SizedBox(height: 8),
            Text(
              groups.error!,
              style: AppTextStyles.error,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet({required this.groupId});

  final String groupId;

  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  final _controller = TextEditingController();
  String? _fieldError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(GroupsProvider groups) async {
    FocusScope.of(context).unfocus();
    final error = validateEmail(_controller.text);
    setState(() => _fieldError = error);
    if (error != null) return;

    final email = _controller.text.trim().toLowerCase();
    final ok = await groups.addMembers(widget.groupId, [email]);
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
      child: Consumer<GroupsProvider>(
        builder: (context, g, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add a member', style: AppTextStyles.pageTitle),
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
                enabled: !g.addingMember,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'friend@example.com',
                  errorText: _fieldError,
                ),
                onChanged: (_) {
                  if (_fieldError != null) setState(() => _fieldError = null);
                },
                onSubmitted: (_) {
                  if (!g.addingMember) _submit(g);
                },
              ),
              if (g.error != null) ...[
                const SizedBox(height: 12),
                Text(g.error!, style: AppTextStyles.error),
              ],
              const SizedBox(height: 20),
              GradientButton(
                label: g.addingMember ? 'Adding...' : 'Add member',
                loading: g.addingMember,
                onPressed: g.addingMember ? null : () => _submit(g),
              ),
            ],
          );
        },
      ),
    );
  }
}
