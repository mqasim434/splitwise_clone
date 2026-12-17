import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/form_validators.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/models/expense.dart';
import 'package:splitup_mobile/models/group.dart';
import 'package:splitup_mobile/providers/auth_provider.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key, required this.group});

  final Group group;

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _description = TextEditingController();
  final _amount = TextEditingController();
  late String _paidBy;
  SplitType _splitType = SplitType.equal;
  late Set<String> _selected;
  final Map<String, TextEditingController> _valueControllers = {};
  String? _descriptionError;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    final me = context.read<AuthProvider>().user?.id;
    _paidBy = me ??
        (widget.group.members.isNotEmpty ? widget.group.members.first.id : '');
    _selected = widget.group.members.map((m) => m.id).toSet();
    for (final m in widget.group.members) {
      _valueControllers[m.id] = TextEditingController();
    }
    context.read<GroupsProvider>().clearError();
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    for (final c in _valueControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _total => double.tryParse(_amount.text.trim()) ?? 0;

  double get _sumValues => _valueControllers.values
      .map((c) => double.tryParse(c.text.trim()) ?? 0)
      .fold(0.0, (a, b) => a + b);

  bool get _canSave {
    if (_description.text.trim().isEmpty || _total <= 0) return false;
    if (_splitType == SplitType.equal) return _selected.isNotEmpty;
    final remaining =
        _splitType == SplitType.exact ? _total - _sumValues : 100 - _sumValues;
    return remaining.abs() < 0.005;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final descriptionError =
        validateRequired(_description.text, label: 'Description');
    final amountError = validateMoneyAmount(_amount.text);
    setState(() {
      _descriptionError = descriptionError;
      _amountError = amountError;
    });
    if (descriptionError != null || amountError != null || !_canSave) return;

    final groups = context.read<GroupsProvider>();

    final filled = _valueControllers.entries
        .where((e) => (double.tryParse(e.value.text.trim()) ?? 0) > 0)
        .toList();

    late final ExpenseDraft draft;
    switch (_splitType) {
      case SplitType.equal:
        draft = ExpenseDraft(
          description: _description.text.trim(),
          amount: _total,
          groupId: widget.group.id,
          paidBy: _paidBy,
          splitType: SplitType.equal,
          participants: _selected.toList(),
        );
      case SplitType.exact:
        draft = ExpenseDraft(
          description: _description.text.trim(),
          amount: _total,
          groupId: widget.group.id,
          paidBy: _paidBy,
          splitType: SplitType.exact,
          exactSplits: filled
              .map(
                (e) => (
                  user: e.key,
                  amount: double.parse(e.value.text.trim()),
                ),
              )
              .toList(),
        );
      case SplitType.percentage:
        draft = ExpenseDraft(
          description: _description.text.trim(),
          amount: _total,
          groupId: widget.group.id,
          paidBy: _paidBy,
          splitType: SplitType.percentage,
          percentSplits: filled
              .map(
                (e) => (
                  user: e.key,
                  percentage: double.parse(e.value.text.trim()),
                ),
              )
              .toList(),
        );
    }

    final ok = await groups.createExpense(draft);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.watch<GroupsProvider>();
    final remaining = _splitType == SplitType.exact
        ? _total - _sumValues
        : _splitType == SplitType.percentage
            ? 100 - _sumValues
            : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text('Add expense', style: AppTextStyles.pageTitle),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Dinner, groceries, Uber...',
                errorText: _descriptionError,
              ),
              onChanged: (_) {
                setState(() {
                  _descriptionError = null;
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Amount',
                hintText: '0.00',
                prefixText: '\$ ',
                errorText: _amountError,
              ),
              onChanged: (_) {
                setState(() {
                  _amountError = null;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _paidBy.isEmpty ? null : _paidBy,
              decoration: const InputDecoration(labelText: 'Paid by'),
              items: widget.group.members
                  .map(
                    (m) => DropdownMenuItem(
                      value: m.id,
                      child: Text(m.name),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _paidBy = v);
              },
            ),
            const SizedBox(height: 16),
            Text('Split type', style: AppTextStyles.label),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final type in SplitType.values) ...[
                  Expanded(
                    child: ChoiceChip(
                      label: Text(type.name),
                      selected: _splitType == type,
                      onSelected: (_) => setState(() => _splitType = type),
                      selectedColor: AppColors.indigo50,
                      labelStyle: TextStyle(
                        color: _splitType == type
                            ? AppColors.indigo600
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (type != SplitType.percentage) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _splitType == SplitType.equal
                  ? 'Split between'
                  : _splitType == SplitType.exact
                      ? 'Exact amounts'
                      : 'Percentages',
              style: AppTextStyles.label,
            ),
            const SizedBox(height: 8),
            ...widget.group.members.map((m) {
              if (_splitType == SplitType.equal) {
                final selected = _selected.contains(m.id);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: selected,
                  title: Text(m.name),
                  subtitle: Text(m.email, style: AppTextStyles.muted),
                  activeColor: AppColors.indigo600,
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _selected.add(m.id);
                      } else {
                        _selected.remove(m.id);
                      }
                    });
                  },
                );
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(m.name, style: AppTextStyles.sectionTitle),
                    ),
                    SizedBox(
                      width: 110,
                      child: TextField(
                        controller: _valueControllers[m.id],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          hintText: _splitType == SplitType.exact ? '0.00' : '0',
                          suffixText:
                              _splitType == SplitType.percentage ? '%' : null,
                          isDense: true,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (_splitType != SplitType.equal) ...[
              const SizedBox(height: 4),
              Text(
                _splitType == SplitType.exact
                    ? 'Remaining: ${formatMoney(remaining)}'
                    : 'Remaining: ${remaining.toStringAsFixed(1)}%',
                style: AppTextStyles.muted.copyWith(
                  color: remaining.abs() < 0.005
                      ? AppColors.positive
                      : AppColors.negative,
                ),
              ),
            ],
            if (groups.error != null) ...[
              const SizedBox(height: 12),
              Text(groups.error!, style: AppTextStyles.error),
            ],
            const SizedBox(height: 20),
            GradientButton(
              label: groups.creatingExpense ? 'Saving...' : 'Save expense',
              loading: groups.creatingExpense,
              onPressed: groups.creatingExpense || !_canSave ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
