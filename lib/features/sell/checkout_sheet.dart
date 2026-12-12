import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/db/database.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../bills/receipt.dart';
import '../parties/party_sheets.dart';
import 'cart.dart';

class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({
    super.key,
    required this.lines,
    required this.shopName,
    required this.onSaved,
    this.customerName,
  });

  final List<CartLine> lines;
  final String shopName;
  final VoidCallback onSaved;
  final String? customerName;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  late final List<CartLine> _lines = [for (final l in widget.lines) l.copy()];
  final _discount = TextEditingController();
  final _received = TextEditingController();
  final _notes = TextEditingController();
  String _mode = 'cash';
  String? _customerId;
  String? _customerName;

  bool _receivedTouched = false;
  bool _busy = false;
  String? _error;

  BillRow? _savedBill;
  List<CartLine>? _savedLines;
  int _savedPaid = 0;
  int _savedDue = 0;
  int _savedChange = 0;

  int get _subtotal =>
      _lines.fold<int>(0, (sum, line) => sum + line.linePaise);
  int get _discountPaise =>
      (parseMoneyToPaise(_discount.text) ?? 0).clamp(0, _subtotal);
  int get _total => _subtotal - _discountPaise;
  int get _receivedPaise =>
      _mode == 'credit' ? 0 : (parseMoneyToPaise(_received.text) ?? 0);
  int get _applied => _receivedPaise.clamp(0, _total);
  int get _due => (_total - _applied).clamp(0, _total);
  int get _change => (_receivedPaise - _total).clamp(0, 1 << 30);

  @override
  void initState() {
    super.initState();
    _customerName = widget.customerName;
    _received.text = moneyForInput(_subtotal);
    _received.addListener(_onReceivedChanged);
  }

  void _onReceivedChanged() {
    if (!_receivedTouched) return;
    setState(() {});
  }

  @override
  void dispose() {
    _received.removeListener(_onReceivedChanged);
    _discount.dispose();
    _received.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _refreshDefaultReceived() {
    if (!_receivedTouched && _mode != 'credit') {
      _received.text = moneyForInput(_total);
    }
  }

  void _setMode(String mode) {
    setState(() {
      final wasCredit = _mode == 'credit';
      _mode = mode;
      _error = null;
      if (mode == 'credit') {
        _received.text = '0';
        _receivedTouched = false;
      } else if (wasCredit || !_receivedTouched) {
        _received.text = moneyForInput(_total);
        _receivedTouched = false;
      }
    });
  }

  Future<void> _pickCustomer() async {
    final pick = await pickParty(
      context,
      ref,
      kind: 'customer',
      selectedId: _customerId,
    );
    if (pick == null) return;
    setState(() {
      if (pick.walkIn) {
        _customerId = null;
        _customerName = null;
      } else {
        _customerId = pick.id;
        _customerName = pick.name;
      }
      _error = null;
    });
  }

  Future<void> _editPrice(CartLine line) async {
    final controller = TextEditingController(
      text: moneyForInput(line.pricePaise),
    );
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l.unitPrice),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: const InputDecoration(prefixText: '₹ '),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l.cancel),
          ),
          FilledButton(
            onPressed: () {
              final v = parseMoneyToPaise(controller.text);
              if (v != null && v >= 0) Navigator.pop(ctx, v);
            },
            child: Text(context.l.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) {
      setState(() {
        line.pricePaise = value;
        _refreshDefaultReceived();
      });
    }
  }

  Future<void> _save() async {
    final validLines = [
      for (final l in _lines)
        if (l.qtyMilli > 0) l,
    ];
    if (validLines.isEmpty) {
      setState(() => _error = context.l.checkoutEmpty);
      return;
    }
    if (_due > 0 && _customerId == null) {
      setState(() => _error = context.l.needCustomerForCredit);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bill = await ref
          .read(salesRepositoryProvider)
          .createSale(
            SaleDraft(
              partyId: _customerId,
              lines: [
                for (final l in validLines)
                  SaleLine(
                    productId: l.productId,
                    name: l.name,
                    unit: l.unit,
                    qtyMilli: l.qtyMilli,
                    unitPricePaise: l.pricePaise,
                    costPaise: l.costPaise,
                  ),
              ],
              discountPaise: _discountPaise,
              paymentMode: _mode == 'credit' ? 'cash' : _mode,
              paidPaise: _applied,
              notes: _notes.text,
              billDate: nowMs(),
            ),
          );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      widget.onSaved();
      setState(() {
        _busy = false;
        _savedBill = bill;
        _savedLines = [for (final l in validLines) l.copy()];
        _savedPaid = _applied;
        _savedDue = _due;
        _savedChange = _change;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _share() async {
    final bill = _savedBill;
    final lines = _savedLines;
    if (bill == null || lines == null) return;
    final text = buildReceipt(
      l: context.l,
      shopName: widget.shopName,
      bill: bill,
      lines: [
        for (final l in lines)
          ReceiptLine(
            name: l.name,
            qtyMilli: l.qtyMilli,
            unit: l.unit,
            pricePaise: l.pricePaise,
            linePaise: l.linePaise,
          ),
      ],
      paidPaise: _savedPaid,
      duePaise: _savedDue,
      partyName: _customerName,
      changePaise: _savedChange,
    );
    await shareReceiptText(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    if (_savedBill != null) {
      return _SavedView(
        bill: _savedBill!,
        total: _savedBill!.totalPaise,
        paid: _savedPaid,
        due: _savedDue,
        change: _savedChange,
        onShare: _share,
        onNewBill: () => Navigator.of(context).pop(),
        onViewBill: (id) => Navigator.of(context).pop(id),
      );
    }

    return Padding(
      padding: sheetInsets(context),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.checkout, style: t.headlineSmall)),
                CsRoundButton(
                  icon: Icons.close_rounded,
                  label: l.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _CustomerRow(
              name: _customerName,
              onTap: _pickCustomer,
            ),
            const SizedBox(height: 14),
            for (final line in _lines) ...[
              _CheckoutLine(
                line: line,
                onQty: (v) {
                  setState(() {
                    if (v <= 0) {
                      _lines.removeWhere((l) => l.productId == line.productId);
                    } else {
                      line.qtyMilli = v;
                    }
                    _refreshDefaultReceived();
                  });
                },
                onPrice: () => _editPrice(line),
                onRemove: () {
                  setState(() {
                    _lines.removeWhere((l) => l.productId == line.productId);
                    _refreshDefaultReceived();
                  });
                },
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.line),
              ),
              child: Column(
                children: [
                  CsMoneyRow(l.subtotal, formatMoney(_subtotal)),
                  if (_subtotal > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: TextFormField(
                        controller: _discount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: InputDecoration(
                          labelText: l.billDiscount,
                          prefixText: '₹ ',
                          isDense: true,
                        ),
                        onChanged: (_) {
                          setState(_refreshDefaultReceived);
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  CsDivider(height: 10),
                  const SizedBox(height: 8),
                  CsMoneyRow(
                    l.total,
                    formatMoney(_total),
                    strong: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(l.paymentMode, style: t.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mode in const ['cash', 'upi', 'card', 'credit'])
                  CsPillChoice(
                    label: switch (mode) {
                      'cash' => l.cash,
                      'upi' => l.upi,
                      'card' => l.card,
                      _ => l.credit,
                    },
                    selected: _mode == mode,
                    onTap: () => _setMode(mode),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (_mode == 'credit')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: c.amberSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  l.paymentLessThanTotal,
                  style: t.bodySmall?.copyWith(color: c.amber),
                ),
              )
            else
              TextField(
                controller: _received,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: InputDecoration(
                  labelText: l.amountReceived,
                  prefixText: '₹ ',
                ),
                onChanged: (v) {
                  _receivedTouched = true;
                  setState(() {});
                },
              ),
            if (_mode != 'credit' && _total > 0 && _receivedPaise > _total)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${l.change}: ${formatMoney(_change)}',
                  style: t.labelLarge?.copyWith(color: c.green),
                ),
              ),
            if (_due > 0 && _mode != 'credit')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${l.balance}: ${formatMoney(_due)}',
                  style: t.labelLarge?.copyWith(color: c.red),
                ),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: _notes,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.notes),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.redSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, size: 18, color: c.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: t.bodySmall?.copyWith(color: c.red),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            CsCta(
              label: l.saveBill,
              icon: Icons.check_rounded,
              busy: _busy,
              onPressed: _busy ? null : _save,
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                l.saleStockHint,
                style: t.labelSmall?.copyWith(
                  color: c.mute,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({this.name, required this.onTap});
  final String? name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final has = name != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: has ? c.primarySoft : c.accentSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(
                has ? Icons.person_rounded : Icons.directions_walk_rounded,
                size: 21,
                color: has ? c.primary : c.amber,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.customer,
                      style: t.labelSmall?.copyWith(
                        color: c.mute,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      name ?? l.walkIn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  has ? l.changeCustomer : l.add,
                  style: t.labelSmall?.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckoutLine extends StatelessWidget {
  const _CheckoutLine({
    required this.line,
    required this.onQty,
    required this.onPrice,
    required this.onRemove,
  });
  final CartLine line;
  final ValueChanged<int> onQty;
  final VoidCallback onPrice;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClothSwatch(seed: line.name, size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall,
                    ),
                    GestureDetector(
                      onTap: onPrice,
                      child: Text(
                        '${formatMoney(line.pricePaise)} / ${line.unit}  ·  ${l.editLine}',
                        style: t.labelSmall?.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 18),
                style: IconButton.styleFrom(
                  minimumSize: const Size(32, 32),
                  foregroundColor: c.mute,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              CsQtyStepper(
                valueMilli: line.qtyMilli,
                unit: line.unit,
                compact: true,
                onChanged: onQty,
              ),
              const Spacer(),
              Text(
                formatMoney(line.linePaise),
                style: t.titleMedium?.copyWith(color: c.ink),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavedView extends StatelessWidget {
  const _SavedView({
    required this.bill,
    required this.total,
    required this.paid,
    required this.due,
    required this.change,
    required this.onShare,
    required this.onNewBill,
    required this.onViewBill,
  });

  final BillRow bill;
  final int total;
  final int paid;
  final int due;
  final int change;
  final VoidCallback onShare;
  final VoidCallback onNewBill;
  final ValueChanged<String> onViewBill;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    return Padding(
      padding: sheetInsets(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: c.greenSoft,
              shape: BoxShape.circle,
              border: Border.all(color: c.green.withValues(alpha: 0.25)),
            ),
            child: Icon(Icons.check_rounded, size: 40, color: c.green),
          ),
          const SizedBox(height: 16),
          Text(l.saleSaved, style: t.headlineSmall),
          const SizedBox(height: 4),
          Text(
            bill.billNo,
            style: t.labelLarge?.copyWith(color: c.mute),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.line),
            ),
            child: Column(
              children: [
                CsMoneyRow(l.total, formatMoney(total), strong: true),
                CsMoneyRow(l.paid, formatMoney(paid)),
                if (due > 0) CsMoneyRow(l.balance, formatMoney(due), tone: c.red),
                if (change > 0) CsMoneyRow(l.change, formatMoney(change), tone: c.green),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CsCta(
            label: l.newBill,
            icon: Icons.add_rounded,
            onPressed: onNewBill,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShare,
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(l.shareBill),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onViewBill(bill.id),
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: Text(l.viewBill),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
