import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'bill_widgets.dart';

class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  final _search = TextEditingController();
  String _q = '';
  String _filter = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final bills = ref.watch(billsProvider).value ?? const <BillWithMeta>[];
    final q = _q.trim().toLowerCase();
    final filtered = [
      for (final b in bills)
        if ((_filter == 'all' || b.bill.kind == _filter) &&
            (q.isEmpty ||
                b.bill.billNo.toLowerCase().contains(q) ||
                (b.partyName ?? '').toLowerCase().contains(q) ||
                (b.partyPhone ?? '').contains(q)))
          b,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 19, Gap.page, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.billsTitle, style: t.headlineMedium),
                    const SizedBox(height: 2),
                    Text(
                      l.billCount(bills.length),
                      style: t.bodySmall?.copyWith(color: c.mute),
                    ),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.receipt_long_rounded, color: c.amber),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: CsSearchField(
            hint: l.searchBill,
            controller: _search,
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: Row(
            children: [
              CsPillChoice(
                label: l.allBills,
                selected: _filter == 'all',
                onTap: () => setState(() => _filter = 'all'),
              ),
              const SizedBox(width: 7),
              CsPillChoice(
                label: l.salesLabel,
                selected: _filter == 'sale',
                onTap: () => setState(() => _filter = 'sale'),
              ),
              const SizedBox(width: 7),
              CsPillChoice(
                label: l.returnsLabel,
                selected: _filter == 'return',
                onTap: () => setState(() => _filter = 'return'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: bills.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.page,
                    18,
                    Gap.page,
                    Gap.bottom,
                  ),
                  children: [
                    CsEmpty(
                      icon: Icons.receipt_long_outlined,
                      title: l.noBills,
                      body: l.noBillsSub,
                      action: FilledButton.icon(
                        onPressed: () => context.go('/sell'),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l.newSale),
                      ),
                    ),
                  ],
                )
              : filtered.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.page,
                    18,
                    Gap.page,
                    Gap.bottom,
                  ),
                  children: [
                    CsEmpty(
                      icon: Icons.search_off_rounded,
                      title: l.noBills,
                      body: l.noBillsSearch,
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.page,
                    10,
                    Gap.page,
                    Gap.bottom,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final b = filtered[i];
                    return BillTile(
                      bill: b,
                      onTap: () => context.push('/bills/${b.bill.id}'),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
