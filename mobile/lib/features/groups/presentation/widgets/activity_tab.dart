import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/models/activity_item.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/shimmer/shimmer.dart';

class ActivityTab extends StatefulWidget {
  const ActivityTab({super.key, required this.groupId});

  final String groupId;

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab> {
  static final _whenFormat = DateFormat('MMM d · h:mm a');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GroupsProvider>().loadActivity(widget.groupId);
    });
  }

  String _label(String name, String id, String? currentUserId) {
    return id == currentUserId ? 'you' : name;
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.watch<GroupsProvider>();
    final userId = context.watch<AuthProvider>().user?.id;

    if (groups.activityLoading && groups.activity.isEmpty) {
      return const _ActivitySkeleton();
    }

    Future<void> refresh() =>
        context.read<GroupsProvider>().loadActivity(widget.groupId);

    if (groups.activityError != null && groups.activity.isEmpty) {
      return RefreshIndicator(
        color: AppColors.indigo600,
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Text(groups.activityError!, style: AppTextStyles.error),
            TextButton(
              onPressed: refresh,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (groups.activity.isEmpty) {
      return RefreshIndicator(
        color: AppColors.indigo600,
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.lgAll,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.indigo50,
                      borderRadius: AppRadii.mdAll,
                    ),
                    child: const Icon(
                      Icons.timeline_rounded,
                      color: AppColors.indigo600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('No activity yet', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: 4),
                  Text(
                    'Expenses and settlements will show up here',
                    style: AppTextStyles.muted,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.indigo600,
      onRefresh: refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        itemCount: groups.activity.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = groups.activity[index];
          return switch (item) {
            ExpenseActivity(
              :final description,
              :final amount,
              :final paidBy,
              :final splitType,
              :final createdAt,
            ) =>
              _ActivityCard(
                icon: Icons.receipt_long_rounded,
                iconBg: AppColors.indigo50,
                iconColor: AppColors.indigo600,
                title: description,
                subtitle:
                    '${_label(paidBy.name, paidBy.id, userId)} paid · $splitType',
                when: createdAt,
                amount: formatMoney(amount),
                amountColor: AppColors.textPrimary,
                whenFormat: _whenFormat,
              ),
            SettlementActivity(
              :final amount,
              :final from,
              :final to,
              :final createdAt,
            ) =>
              _ActivityCard(
                icon: Icons.payments_rounded,
                iconBg: AppColors.positiveSoft,
                iconColor: AppColors.positive,
                title: 'Settlement',
                subtitle:
                    '${_label(from.name, from.id, userId)} → ${_label(to.name, to.id, userId)}',
                when: createdAt,
                amount: formatMoney(amount),
                amountColor: AppColors.positive,
                whenFormat: _whenFormat,
              ),
          };
        },
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.when,
    required this.amount,
    required this.amountColor,
    required this.whenFormat,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final DateTime? when;
  final String amount;
  final Color amountColor;
  final DateFormat whenFormat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.lgAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.sectionTitle.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.muted.copyWith(fontSize: 12)),
                if (when != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    whenFormat.format(when!.toLocal()),
                    style: AppTextStyles.muted.copyWith(fontSize: 11),
                  ),
                ],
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

class _ActivitySkeleton extends StatelessWidget {
  const _ActivitySkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          for (var i = 0; i < 5; i++)
            ShimmerCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: const Row(
                children: [
                  ShimmerBone(width: 40, height: 40, radius: AppRadii.md),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBone(width: 140, height: 14),
                        SizedBox(height: 8),
                        ShimmerBone(width: 100, height: 12),
                      ],
                    ),
                  ),
                  ShimmerBone(width: 48, height: 14),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
