import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/util/ui.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.productId});
  final String? productId;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _category = TextEditingController(text: 'Cloth');
  final _color = TextEditingController();
  final _purchase = TextEditingController();
  final _sale = TextEditingController();
  final _low = TextEditingController();
  final _opening = TextEditingController();
  final _notes = TextEditingController();
  String _unit = 'm';
  bool _ready = false;
  bool _busy = false;

  bool get _isNew => widget.productId == null;

  @override
  void initState() {
    super.initState();
    if (_isNew) {
      _ready = true;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final db = ref.read(databaseProvider);
    final row = await (db.select(
      db.products,
    )..where((t) => t.id.equals(widget.productId!))).getSingle();
    if (!mounted) return;
    _name.text = row.name;
    _code.text = row.code;
    _category.text = row.category;
    _color.text = row.colorName;
    _purchase.text = row.purchasePaise > 0 ? moneyForInput(row.purchasePaise) : '';
    _sale.text = row.salePaise > 0 ? moneyForInput(row.salePaise) : '';
    _low.text = row.lowStockMilli > 0 ? formatQtyNum(row.lowStockMilli) : '';
    _notes.text = row.notes;
    _unit = row.unit;
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _category.dispose();
    _color.dispose();
    _purchase.dispose();
    _sale.dispose();
    _low.dispose();
    _opening.dispose();
    _notes.dispose();
    super.dispose();
  }

  int get _purchasePaise => parseMoneyToPaise(_purchase.text) ?? 0;
  int get _salePaise => parseMoneyToPaise(_sale.text) ?? 0;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .saveProduct(
            ProductDraft(
              id: widget.productId,
              name: _name.text,
              code: _code.text,
              category: _category.text,
              colorName: _color.text,
              unit: _unit,
              purchasePaise: _purchasePaise,
              salePaise: _salePaise,
              lowStockMilli: parseQtyToMilli(_low.text) ?? 0,
              notes: _notes.text,
              openingStockMilli: _isNew
                  ? (parseQtyToMilli(_opening.text) ?? 0)
                  : 0,
            ),
          );
      if (!mounted) return;
      showToast(context, context.l.productSaved);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showToast(context, '${context.l.somethingWentWrong} $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final categories = ref.watch(categoriesProvider).value ?? const <String>[];
    final belowCost = _salePaise > 0 && _purchasePaise > 0 && _salePaise < _purchasePaise;
    final margin = _salePaise - _purchasePaise;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CsBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CsAppBar(
                title: Text(_isNew ? l.newProduct : l.editProduct),
                subtitle: _isNew ? l.productDetails : l.editProduct,
              ),
              Expanded(
                child: !_ready
                    ? const Center(child: CircularProgressIndicator())
                    : Form(
                        key: _form,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            Gap.page,
                            6,
                            Gap.page,
                            30,
                          ),
                          children: [
                            Text(l.productName, style: t.labelLarge),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _name,
                              autofocus: _isNew,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: l.productNameHint,
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? l.requiredField
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _code,
                                    textInputAction: TextInputAction.next,
                                    decoration: InputDecoration(
                                      labelText: l.itemCode,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _color,
                                    textInputAction: TextInputAction.next,
                                    textCapitalization: TextCapitalization.words,
                                    decoration: InputDecoration(
                                      labelText: l.colour,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _category,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l.category,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 44,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  for (final cat in {
                                    'Cloth',
                                    'Saree',
                                    'Shirt',
                                    'Pant',
                                    'Dhoti',
                                    'Other',
                                    ...categories,
                                  }) ...[
                                    CsPillChoice(
                                      label: cat,
                                      selected: _category.text == cat,
                                      onTap: () => setState(
                                        () => _category.text = cat,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(l.unit, style: t.labelLarge),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _UnitCard(
                                    icon: Icons.straighten_rounded,
                                    title: l.meter,
                                    subtitle: l.unitMeterHint,
                                    selected: _unit == 'm',
                                    onTap: () => setState(() => _unit = 'm'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _UnitCard(
                                    icon: Icons.checkroom_rounded,
                                    title: l.piece,
                                    subtitle: l.unitPieceHint,
                                    selected: _unit == 'pcs',
                                    onTap: () => setState(() => _unit = 'pcs'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _purchase,
                                    keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: l.buyingPrice,
                                      prefixText: '₹ ',
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _sale,
                                    keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: l.sellingPrice,
                                      prefixText: '₹ ',
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                        ? l.requiredField
                                        : null,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ],
                            ),
                            if (belowCost)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      size: 16,
                                      color: c.amber,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        l.priceBelowCost,
                                        style: t.labelSmall?.copyWith(
                                          color: c.amber,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (_purchasePaise > 0 && _salePaise > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '${l.profit}: ${formatMoney(margin)} / ${_unit == 'm' ? l.meter.toLowerCase() : l.piece.toLowerCase()}',
                                  style: t.labelSmall?.copyWith(
                                    color: c.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _low,
                                    keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: l.lowStockAlert,
                                      suffixText: _unit,
                                    ),
                                  ),
                                ),
                                if (_isNew) ...[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _opening,
                                      keyboardType: const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l.openingStock,
                                        suffixText: _unit,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (_isNew)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  l.openingStockHint,
                                  style: t.labelSmall?.copyWith(color: c.mute),
                                ),
                              ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _notes,
                              textCapitalization: TextCapitalization.sentences,
                              minLines: 2,
                              maxLines: 3,
                              decoration: InputDecoration(labelText: l.notes),
                            ),
                            const SizedBox(height: 22),
                            CsCta(
                              label: l.saveProduct,
                              icon: Icons.check_rounded,
                              busy: _busy,
                              onPressed: _busy ? null : _save,
                            ),
                          ],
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

class _UnitCard extends StatelessWidget {
  const _UnitCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? c.primarySoft : c.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? c.primary : c.line,
              width: selected ? 1.8 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: selected ? c.primary : c.mute),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.titleSmall?.copyWith(
                        color: selected ? c.primary : c.ink,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelSmall?.copyWith(
                        color: c.mute,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 18, color: c.primary),
            ],
          ),
        ),
      ),
    );
  }
}
