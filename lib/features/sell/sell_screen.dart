import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/util/ui.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'cart.dart';
import 'checkout_sheet.dart';

class SellScreen extends ConsumerStatefulWidget {
  const SellScreen({super.key});

  @override
  ConsumerState<SellScreen> createState() => _SellScreenState();
}

/// One open customer bill. Several can stay open at the same time; the shop
/// keeps serving while the previous customer pays later.
class _OpenBill {
  _OpenBill();

  String name = '';
  final Map<String, CartLine> lines = {};

  int get totalPaise =>
      lines.values.fold<int>(0, (sum, line) => sum + line.linePaise);
  int get piecesMilli =>
      lines.values.fold<int>(0, (sum, line) => sum + line.qtyMilli);
}

class _SellScreenState extends ConsumerState<SellScreen> {
  final _search = TextEditingController();
  final List<_OpenBill> _bills = [_OpenBill()];
  int _active = 0;
  String _query = '';
  String _category = 'All';
  bool _showTip = true;

  _OpenBill get _bill => _bills[_active];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _newBill() {
    setState(() {
      _bills.add(_OpenBill());
      _active = _bills.length - 1;
    });
  }

  void _closeBill() {
    setState(() {
      _bills.removeAt(_active);
      if (_bills.isEmpty) _bills.add(_OpenBill());
      if (_active >= _bills.length) _active = _bills.length - 1;
    });
  }

  /// Pieces already promised to other open bills.
  int _reservedElsewhere(String productId) {
    var reserved = 0;
    for (var i = 0; i < _bills.length; i++) {
      if (i == _active) continue;
      reserved += _bills[i].lines[productId]?.qtyMilli ?? 0;
    }
    return reserved;
  }

  int _available(ProductStock p) {
    final left = p.stockMilli - _reservedElsewhere(p.product.id);
    return left < 0 ? 0 : left;
  }

  void _add(ProductStock p) {
    final line = _bill.lines[p.product.id];
    final available = _available(p);
    if (line == null) {
      if (available < 1000) {
        _say('${p.product.name}: ${context.l.outOfStock}');
        return;
      }
      setState(() {
        _bill.lines[p.product.id] = CartLine(
          productId: p.product.id,
          name: p.product.name,
          unit: p.product.unit,
          qtyMilli: 1000,
          pricePaise: p.product.salePaise,
          costPaise: p.product.purchasePaise,
          stockMilli: available,
        );
        _showTip = false;
      });
      return;
    }
    final next = line.qtyMilli + line.stepMilli;
    if (next > available) {
      _say('${p.product.name}: ${formatQtyNum(available)} ${context.l.stockLeft}');
      return;
    }
    setState(() {
      line.qtyMilli = next;
      _showTip = false;
    });
  }

  void _removeOne(ProductStock p) {
    final line = _bill.lines[p.product.id];
    if (line == null) return;
    setState(() {
      final next = line.qtyMilli - line.stepMilli;
      if (next < line.stepMilli) {
        _bill.lines.remove(p.product.id);
      } else {
        line.qtyMilli = next;
      }
    });
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _takePayment() async {
    if (_bill.lines.isEmpty) return;
    final shop = ref.read(appSettingsProvider).shopName;
    final billName = _bill.name;
    final viewId = await showCsSheet<String>(
      context,
      (_) => CheckoutSheet(
        lines: _bill.lines.values.toList(),
        shopName: shop,
        customerName: billName.isEmpty ? null : billName,
        onSaved: _closeBill,
      ),
    );
    if (viewId != null && mounted) {
      context.push('/bills/$viewId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(appSettingsProvider);
    final products = ref.watch(productsProvider).value ?? const <ProductStock>[];
    final categories = ref.watch(categoriesProvider).value ?? const <String>[];
    final q = _query.trim().toLowerCase();
    final filtered = [
      for (final p in products)
        if ((_category == 'All' || p.product.category == _category) &&
            (q.isEmpty ||
                p.product.name.toLowerCase().contains(q) ||
                p.product.code.toLowerCase().contains(q) ||
                p.product.colorName.toLowerCase().contains(q)))
          p,
    ];
    final shopName = settings.shopName.trim().isEmpty
        ? settings.displayShopName
        : settings.shopName.trim();

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 210),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    shopName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.headlineMedium,
                  ),
                ),
                const SizedBox(width: 8),
                CsTag(l.saved, tone: TagTone.green),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < _bills.length; i++) ...[
                    _BillChip(
                      label: _bills[i].name.trim().isEmpty
                          ? '${l.bill} ${i + 1}'
                          : _bills[i].name.trim(),
                      pieces: _bills[i].lines.length,
                      total: formatMoney(_bills[i].totalPaise),
                      selected: i == _active,
                      onTap: () => setState(() => _active = i),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _BillChip(
                    label: '+ ${l.newBill}',
                    selected: false,
                    onTap: _newBill,
                  ),
                ],
              ),
            ),
            if (_showTip && products.isNotEmpty) ...[
              const SizedBox(height: 12),
              _TipCard(title: l.howToSell, body: l.howToSellBody),
            ],
            const SizedBox(height: 12),
            CsSearchField(
              hint: l.findProduct,
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  CsPillChoice(
                    label: l.all,
                    selected: _category == 'All',
                    onTap: () => setState(() => _category = 'All'),
                  ),
                  const SizedBox(width: 7),
                  for (final cat in categories) ...[
                    CsPillChoice(
                      label: cat,
                      selected: _category == cat,
                      onTap: () => setState(() => _category = cat),
                    ),
                    const SizedBox(width: 7),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (products.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: CsEmpty(
                  icon: Icons.checkroom_rounded,
                  title: l.noProducts,
                  body: l.noProductsSub,
                  action: FilledButton.icon(
                    onPressed: () => context.push('/stock/new'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l.addProduct),
                  ),
                ),
              )
            else if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: CsCard(child: Text(l.noProductsFound, style: t.bodyMedium)),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 150,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.82,
                    ),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final p = filtered[i];
                  return _ProductTile(
                    product: p,
                    quantity: _bill.lines[p.product.id]?.qtyMilli ?? 0,
                    available: _available(p),
                    onAdd: () => _add(p),
                    onRemove: () => _removeOne(p),
                  );
                },
              ),
          ],
        ),
        if (_bill.lines.isNotEmpty)
          Positioned(
            left: 12,
            right: 12,
            bottom: 96,
            child: _BillBar(
              label:
                  '${_bill.name.trim().isEmpty ? '${l.bill} ${_active + 1}' : _bill.name.trim()} · ${formatQty(_bill.piecesMilli, l.items)}',
              total: formatMoney(_bill.totalPaise),
              onTap: _takePayment,
            ),
          ),
        if (_bill.lines.isNotEmpty)
          Positioned(
            right: 20,
            bottom: 152,
            child: Material(
              color: c.card,
              shape: const CircleBorder(),
              elevation: 2,
              child: IconButton(
                tooltip: l.clearCart,
                onPressed: _clear,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _clear() async {
    final ok = await showConfirm(
      context,
      title: context.l.clearCart,
      body: context.l.clearCartConfirm,
      confirmLabel: context.l.clearCart,
      danger: true,
    );
    if (ok && mounted) {
      setState(() => _bills.removeAt(_active));
      _closeBill();
    }
  }
}

class _BillChip extends StatelessWidget {
  const _BillChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.pieces,
    this.total,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? pieces;
  final String? total;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primary : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? c.primary : c.line, width: 1.2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall?.copyWith(
                    color: selected ? c.onPrimary : c.ink,
                  ),
                ),
                if (pieces != null && total != null)
                  Text(
                    '$pieces · $total',
                    style: t.labelSmall?.copyWith(
                      color: selected
                          ? c.onPrimary.withValues(alpha: 0.7)
                          : c.mute,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.product,
    required this.quantity,
    required this.available,
    required this.onAdd,
    required this.onRemove,
  });

  final ProductStock product;
  final int quantity;
  final int available;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  static const _colourMap = {
    'blue': Color(0xFF3B6FD4),
    'black': Color(0xFF2A2A2A),
    'red': Color(0xFFD33A3A),
    'pink': Color(0xFFE75A9A),
    'green': Color(0xFF2E9A5B),
    'white': Color(0xFFBFC4D6),
    'yellow': Color(0xFFE3B800),
    'maroon': Color(0xFF8A1C3A),
    'grey': Color(0xFF888888),
    'gray': Color(0xFF888888),
    'orange': Color(0xFFE8742A),
    'purple': Color(0xFF7B48C4),
  };

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final p = product.product;
    final soldOut = available < 1000 && quantity == 0;
    final strip =
        _colourMap[(p.colorName).trim().toLowerCase()] ?? const Color(0xFF9AA3C2);
    return Opacity(
      opacity: soldOut ? 0.45 : 1,
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onAdd,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: quantity > 0 ? c.accent : c.line,
                width: quantity > 0 ? 2 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 7,
                    child: ColoredBox(color: strip),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall?.copyWith(fontSize: 14),
                        ),
                        Text(
                          [p.colorName.trim(), p.category]
                              .where((s) => s.isNotEmpty)
                              .join(' '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelSmall?.copyWith(
                            color: c.mute,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatMoney(p.salePaise),
                          style: t.titleSmall?.copyWith(color: c.ink),
                        ),
                        Text(
                          soldOut
                              ? l.outOfStockTag
                              : '${formatQtyNum(available)} ${l.stockLeft}',
                          maxLines: 1,
                          style: t.labelSmall?.copyWith(
                            color: soldOut ? c.red : c.mute,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (quantity > 0) ...[
                    Positioned(
                      top: -6,
                      right: -6,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 30),
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          formatQtyNum(quantity),
                          style: t.labelSmall?.copyWith(
                            color: c.onAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Semantics(
                        button: true,
                        label: '${l.remove} ${p.name}',
                        child: Material(
                          color: c.bg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: c.line),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: onRemove,
                            child: const SizedBox(
                              width: 34,
                              height: 34,
                              child: Icon(Icons.remove_rounded, size: 20),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BillBar extends StatelessWidget {
  const _BillBar({
    required this.label,
    required this.total,
    required this.onTap,
  });

  final String label;
  final String total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Material(
      color: c.accent,
      borderRadius: BorderRadius.circular(18),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall?.copyWith(color: c.onAccent),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$total ›',
                style: t.titleMedium?.copyWith(
                  color: c.onAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.accent, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleSmall),
          const SizedBox(height: 4),
          Text(body, style: t.bodySmall?.copyWith(color: c.mute)),
        ],
      ),
    );
  }
}
