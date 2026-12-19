import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/models/expense.dart';

class ExpenseDetailSheet extends StatelessWidget {
  const ExpenseDetailSheet({super.key, required this.expense});

  final Expense expense;

  static final _whenFormat = DateFormat('EEE, MMM d, y · h:mm a');

  static Future<void> show(BuildContext context, Expense expense) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => ExpenseDetailSheet(expense: expense),
    );
  }

  String get _splitLabel => switch (expense.splitType) {
        SplitType.equal => 'Equal',
        SplitType.exact => 'exact amounts',
        SplitType.percentage => 'percentage',
      };

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 12, 24, bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.indigo50,
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.indigo600,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.description,
                        style: AppTextStyles.pageTitle.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatMoney(expense.amount),
                        style: AppTextStyles.sectionTitle.copyWith(
                          color: AppColors.indigo600,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _MetaRow(
              label: 'Paid by',
              value: expense.paidBy.name.isEmpty
                  ? 'Unknown'
                  : expense.paidBy.name,
            ),
            _MetaRow(label: 'Split', value: _splitLabel),
            if (expense.createdAt != null)
              _MetaRow(
                label: 'When',
                value: _whenFormat.format(expense.createdAt!.toLocal()),
              ),
            if (expense.paidBy.email.isNotEmpty)
              _MetaRow(label: 'Payer email', value: expense.paidBy.email),
            const SizedBox(height: 8),
            Text('Split details', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 10),
            if (expense.splits.isEmpty)
              Text(
                'No split breakdown available',
                style: AppTextStyles.muted,
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.35,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: expense.splits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final split = expense.splits[index];
                    final name = split.user.name.isEmpty
                        ? 'Member'
                        : split.user.name;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: AppRadii.mdAll,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.indigo500,
                            child: Text(
                              initialsOf(name),
                              style: AppTextStyles.avatar,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: AppTextStyles.sectionTitle
                                      .copyWith(fontSize: 14),
                                ),
                                if (split.user.email.isNotEmpty)
                                  Text(
                                    split.user.email,
                                    style: AppTextStyles.muted
                                        .copyWith(fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            formatMoney(split.amount),
                            style: AppTextStyles.sectionTitle.copyWith(
                              fontSize: 14,
                              color: AppColors.indigo600,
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
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: AppTextStyles.muted),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.sectionTitle.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
