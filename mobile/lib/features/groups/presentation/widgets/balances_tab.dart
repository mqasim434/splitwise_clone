import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/features/groups/presentation/widgets/settle_up_sheet.dart';
import 'package:splitup_mobile/models/balance.dart';
import 'package:splitup_mobile/models/user.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/shimmer/shimmer.dart';

class BalancesTab extends StatefulWidget {
  const BalancesTab({super.key, required this.groupId});

  final String groupId;

  @override
  State<BalancesTab> createState() => _BalancesTabState();
}

class _BalancesTabState extends State<BalancesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GroupsProvider>().loadBalances(widget.groupId);
    });
  }

  Future<void> _openSettle(SimplifiedTransfer transfer) async {
    final groups = context.read<GroupsProvider>();
    groups.clearBalancesError();
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SettleUpSheet(
        groupId: widget.groupId,
        transfer: transfer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final groups = context.watch<GroupsProvider>();
    final me = context.watch<AuthProvider>().user;

    if (groups.balancesLoading && groups.balances.isEmpty) {
      return const _BalancesSkeleton();
    }

    Future<void> refresh() =>
        context.read<GroupsProvider>().loadBalances(widget.groupId);

    if (groups.balancesError != null && groups.balances.isEmpty) {
      return RefreshIndicator(
        color: AppColors.indigo600,
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Text(groups.balancesError!, style: AppTextStyles.error),
            TextButton(
              onPressed: refresh,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final allSettled =
        groups.balances.every((b) => b.amount.abs() < 0.005);
    final myOutgoing = groups.simplified
        .where((t) => t.from.isSameAs(me))
        .toList();

    return RefreshIndicator(
      color: AppColors.indigo600,
      onRefresh: refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.lgAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Balances', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 12),
                if (allSettled)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.positiveSoft,
                            borderRadius: AppRadii.lgAll,
                          ),
                          child: const Icon(
                            Icons.balance_rounded,
                            color: AppColors.positive,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('All settled up', style: AppTextStyles.sectionTitle),
                        const SizedBox(height: 4),
                        Text(
                          'No one owes anyone in this group',
                          style: AppTextStyles.muted,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  ...groups.balances.map((row) {
                    final isYou = row.user.isSameAs(me);
                    final owed = row.amount > 0.005;
                    final owes = row.amount < -0.005;
                    final label = owed
                        ? 'gets back ${formatMoney(row.amount.abs())}'
                        : owes
                            ? 'owes ${formatMoney(row.amount.abs())}'
                            : 'settled';
                    final color = owed
                        ? AppColors.positive
                        : owes
                            ? AppColors.negative
                            : AppColors.textMuted;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.indigo500,
                            child: Text(
                              initialsOf(row.user.name),
                              style: AppTextStyles.avatar,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isYou
                                      ? '${row.user.name} (you)'
                                      : row.user.name,
                                  style: AppTextStyles.sectionTitle
                                      .copyWith(fontSize: 14),
                                ),
                                Text(row.user.email, style: AppTextStyles.muted),
                              ],
                            ),
                          ),
                          Flexible(
                            child: Text(
                              label,
                              textAlign: TextAlign.end,
                              style: AppTextStyles.bodySm.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          if (!allSettled) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.lgAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Settle up', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: 4),
                  Text(
                    myOutgoing.isNotEmpty
                        ? 'Payments you can record now'
                        : 'Suggested payments to clear the group',
                    style: AppTextStyles.muted,
                  ),
                  const SizedBox(height: 14),
                  if (groups.simplified.isEmpty)
                    Text(
                      'No suggested payments yet. Pull to refresh after adding an expense.',
                      style: AppTextStyles.muted,
                    )
                  else ...[
                    // Your payments first — with a clear full-width CTA
                    if (myOutgoing.isNotEmpty) ...[
                      ...myOutgoing.map(
                        (transfer) => _SettleCard(
                          transfer: transfer,
                          me: me,
                          highlight: true,
                          onRecord: () => _openSettle(transfer),
                        ),
                      ),
                      if (groups.simplified.length > myOutgoing.length) ...[
                        const SizedBox(height: 8),
                        Text('Other payments', style: AppTextStyles.muted),
                        const SizedBox(height: 8),
                      ],
                    ],
                    ...groups.simplified
                        .where((t) => !t.from.isSameAs(me))
                        .map(
                          (transfer) => _SettleCard(
                            transfer: transfer,
                            me: me,
                            highlight: false,
                            onRecord: null,
                          ),
                        ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SettleCard extends StatelessWidget {
  const _SettleCard({
    required this.transfer,
    required this.me,
    required this.highlight,
    required this.onRecord,
  });

  final SimplifiedTransfer transfer;
  final User? me;
  final bool highlight;
  final VoidCallback? onRecord;

  @override
  Widget build(BuildContext context) {
    final youPay = transfer.from.isSameAs(me);
    final youReceive = transfer.to.isSameAs(me);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? AppColors.indigo50 : AppColors.inputFill,
        borderRadius: AppRadii.mdAll,
        border: Border.all(
          color: highlight ? AppColors.indigo200 : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${youPay ? 'You' : transfer.from.name} → ${youReceive ? 'you' : transfer.to.name}',
                  style: AppTextStyles.sectionTitle.copyWith(fontSize: 14),
                ),
              ),
              Text(
                formatMoney(transfer.amount),
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.indigo600,
                ),
              ),
            ],
          ),
          if (onRecord != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRecord,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.indigo600,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(44),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.mdAll,
                ),
              ),
              icon: const Icon(Icons.payments_rounded, size: 18),
              label: Text('Record ${formatMoney(transfer.amount)} payment'),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              youReceive
                  ? 'Waiting for ${transfer.from.name} to record this payment'
                  : 'Only ${transfer.from.name} can record this payment',
              style: AppTextStyles.muted.copyWith(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _BalancesSkeleton extends StatelessWidget {
  const _BalancesSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          ShimmerCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBone(width: 96, height: 16),
                const SizedBox(height: 16),
                for (var i = 0; i < 3; i++) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        ShimmerBone.circle(size: 36),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBone(width: 120, height: 14),
                              SizedBox(height: 6),
                              ShimmerBone(width: 160, height: 12),
                            ],
                          ),
                        ),
                        ShimmerBone(width: 72, height: 14),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
