import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitup_mobile/core/theme/app_theme.dart';
import 'package:splitup_mobile/core/utils/form_validators.dart';
import 'package:splitup_mobile/core/utils/format_money.dart';
import 'package:splitup_mobile/models/balance.dart';
import 'package:splitup_mobile/providers/groups_provider.dart';
import 'package:splitup_mobile/shared/widgets/gradient_button.dart';

class SettleUpSheet extends StatefulWidget {
  const SettleUpSheet({
    super.key,
    required this.groupId,
    required this.transfer,
  });

  final String groupId;
  final SimplifiedTransfer transfer;

  @override
  State<SettleUpSheet> createState() => _SettleUpSheetState();
}

class _SettleUpSheetState extends State<SettleUpSheet> {
  late final TextEditingController _amountController;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.transfer.amount.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit(GroupsProvider groups) async {
    FocusScope.of(context).unfocus();
    final error = validateMoneyAmount(_amountController.text);
    if (error != null) {
      setState(() => _localError = error);
      return;
    }
    final amount = double.parse(_amountController.text.trim());
    setState(() => _localError = null);
    groups.clearBalancesError();
    final ok = await groups.createSettlement(
      groupId: widget.groupId,
      toUserId: widget.transfer.to.id,
      amount: amount,
    );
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
              Text('Record payment', style: AppTextStyles.pageTitle),
              const SizedBox(height: 6),
              Text(
                'You → ${widget.transfer.to.name}',
                style: AppTextStyles.pageSubtitle,
              ),
              const SizedBox(height: 8),
              Text(
                'Suggested ${formatMoney(widget.transfer.amount)}',
                style: AppTextStyles.muted,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                textInputAction: TextInputAction.done,
                enabled: !g.settling,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\$ ',
                  errorText: _localError,
                ),
                onChanged: (_) {
                  if (_localError != null) setState(() => _localError = null);
                },
                onSubmitted: (_) {
                  if (!g.settling) _submit(g);
                },
              ),
              if (g.balancesError != null) ...[
                const SizedBox(height: 12),
                Text(g.balancesError!, style: AppTextStyles.error),
              ],
              const SizedBox(height: 20),
              GradientButton(
                label: g.settling ? 'Recording...' : 'Record payment',
                loading: g.settling,
                onPressed: g.settling ? null : () => _submit(g),
              ),
            ],
          );
        },
      ),
    );
  }
}
