import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/util/ui.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

Future<void> showCollectPaymentSheet(
  BuildContext context,
  WidgetRef ref,
  BillWithMeta bill,
) async {
  await showCsSheet<void>(
    context,
    (_) => _CollectPaymentSheet(bill: bill, ref: ref),
  );
}

class _CollectPaymentSheet extends ConsumerStatefulWidget {
  const _CollectPaymentSheet({required this.bill, required this.ref});
  final BillWithMeta bill;
  final WidgetRef ref;

  @override
  ConsumerState<_CollectPaymentSheet> createState() =>
      _CollectPaymentSheetState();
}

class _CollectPaymentSheetState extends ConsumerState<_CollectPaymentSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: moneyForInput(widget.bill.duePaise),
  );
  String _mode = 'cash';
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseMoneyToPaise(_amount.text) ?? 0;
    if (amount <= 0) {
      showToast(context, context.l.invalidNumber, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(salesRepositoryProvider)
          .collectBillPayment(
            widget.bill.bill.id,
            amount.clamp(0, widget.bill.duePaise),
            _mode,
            'Balance payment',
          );
      if (mounted) {
        Navigator.of(context).pop();
        showToast(context, context.l.collectedAmount(formatMoney(amount)));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showToast(context, '${context.l.somethingWentWrong} $e', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final c = context.cs;
    return Padding(
      padding: sheetInsets(context),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.collectPayment, style: t.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${widget.bill.bill.billNo} · ${widget.bill.displayParty.isEmpty ? l.walkInShort : widget.bill.displayParty}',
              style: t.bodyMedium?.copyWith(color: c.mute),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.dueAmount,
                      style: t.labelLarge?.copyWith(color: c.primary),
                    ),
                  ),
                  Text(
                    formatMoney(widget.bill.duePaise),
                    style: t.headlineSmall?.copyWith(color: c.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l.amountToCollect,
                prefixText: '₹ ',
              ),
            ),
            const SizedBox(height: 14),
            Text(l.paymentMode, style: t.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final mode in const ['cash', 'upi', 'card'])
                  CsPillChoice(
                    label: switch (mode) {
                      'cash' => l.cash,
                      'upi' => l.upi,
                      _ => l.card,
                    },
                    selected: _mode == mode,
                    onTap: () => setState(() => _mode = mode),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            CsCta(
              label: l.save,
              icon: Icons.check_rounded,
              busy: _busy,
              onPressed: _busy ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
