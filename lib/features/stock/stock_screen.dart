import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class StockScreen extends ConsumerWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(appSettingsProvider);
    final products = ref.watch(productsProvider);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        CsHeader(
          title: l.stockTitle,
          subtitle: l.products,
          action: CsRoundButton(
            icon: Icons.add_rounded,
            label: l.addStock,
            onPressed: () => context.push('/stock/new'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 16, Gap.page, 0),
          child: CsCta(
            label: l.addStock,
            icon: Icons.archive_rounded,
            onPressed: () => context.push('/stock/new'),
          ),
        ),
        const SizedBox(height: 20),
        if (products.isLoading)
          const Padding(
            padding: EdgeInsets.all(Gap.page),
            child: CsLoading(),
          )
        else if ((products.value ?? const <ProductStock>[]).isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: CsEmpty(
              icon: Icons.inventory_2_outlined,
              title: l.noProducts,
              body: l.noProductsSub,
              action: TextButton.icon(
                onPressed: () => context.push('/stock/new'),
                icon: const Icon(Icons.add_rounded),
                label: Text(l.addProduct),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: Column(
              children: [
                for (final p in products.value!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CsCard(
                      onTap: () => context.push('/stock/${p.product.id}'),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClothSwatch(seed: p.product.name, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  p.product.colorName.trim().isEmpty
                                      ? (p.product.code.trim().isEmpty
                                            ? p.product.category
                                            : p.product.code)
                                      : p.product.colorName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.labelSmall?.copyWith(
                                    color: c.mute,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CsTag(
                            p.isOut
                                ? l.outOfStockTag
                                : formatQty(p.stockMilli, p.product.unit),
                            tone: p.isOut
                                ? TagTone.red
                                : (p.isLow ? TagTone.amber : TagTone.green),
                          ),
                          if (settings.canCountStock)
                            IconButton(
                              tooltip: l.adjustStock,
                              onPressed: () => _openCount(context, ref, p),
                              icon: const Icon(Icons.tune_rounded, size: 20),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: Gap.bottom),
      ],
    );
  }

  Future<void> _openCount(
    BuildContext context,
    WidgetRef ref,
    ProductStock product,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CountSheet(product: product),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l.stockAdjusted)));
    }
  }
}

class _CountSheet extends ConsumerStatefulWidget {
  const _CountSheet({required this.product});

  final ProductStock product;

  @override
  ConsumerState<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends ConsumerState<_CountSheet> {
  late final TextEditingController _count = TextEditingController(
    text: formatQtyNum(widget.product.stockMilli),
  );
  bool _busy = false;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final pieces = double.tryParse(_count.text.trim()) ?? 0;
    final counted = (pieces * 1000).round();
    setState(() => _busy = true);
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .adjustStock(
            widget.product.product.id,
            counted,
            context.l.correction,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        6,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.product.product.name, style: t.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '${l.currentStock}: ${formatQty(widget.product.stockMilli, widget.product.product.unit)}',
            style: t.bodyMedium?.copyWith(color: c.mute),
          ),
          const SizedBox(height: 16),
          CsNumberField(
            controller: _count,
            label: l.physicalCount,
            suffix: widget.product.product.unit,
            autofocus: true,
          ),
          const SizedBox(height: 18),
          CsCta(
            label: l.save,
            icon: Icons.check_rounded,
            busy: _busy,
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    );
  }
}
