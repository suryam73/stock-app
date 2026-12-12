import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'payment_sheet.dart';
import 'receipt.dart';

class BillDetailScreen extends ConsumerWidget {
  const BillDetailScreen({super.key, required this.billId});
  final String billId;

  Future<void> _share(
    BuildContext context,
    WidgetRef ref,
    BillWithMeta bill,
  ) async {
    final items = ref.read(billItemsProvider(billId)).value ?? const [];
    final shop = ref.read(appSettingsProvider).shopName;
    final text = buildReceiptText(
      l: context.l,
      shopName: shop,
      bill: bill,
      items: items,
    );
    await shareReceiptText(text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final billAsync = ref.watch(billProvider(billId));
    final bill = billAsync.value;
    final items = ref.watch(billItemsProvider(billId)).value ?? const [];
    final payments = ref.watch(billPaymentsProvider(billId)).value ?? const [];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CsBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CsAppBar(
                title: Text(bill?.bill.billNo ?? l.bill),
                subtitle: bill == null
                    ? null
                    : (bill.isSale ? l.saleLabel : l.returnLabel),
                actions: [
                  if (bill != null)
                    CsRoundButton(
                      icon: Icons.share_rounded,
                      label: l.shareReceipt,
                      onPressed: () => _share(context, ref, bill),
                    ),
                ],
              ),
              Expanded(
                child: bill == null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            billAsync.isLoading ? l.noData : l.noData,
                            style: t.bodyMedium?.copyWith(color: c.mute),
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          Gap.page,
                          6,
                          Gap.page,
                          30,
                        ),
                        children: [
                          _BillHero(bill: bill),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _ActionTile(
                                  icon: Icons.share_rounded,
                                  label: l.shareReceipt,
                                  onTap: () => _share(context, ref, bill),
                                ),
                              ),
                              if (bill.isSale && bill.duePaise > 0) ...[
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.payments_rounded,
                                    label: l.collectPayment,
                                    accent: true,
                                    onTap: () => showCollectPaymentSheet(
                                      context,
                                      ref,
                                      bill,
                                    ),
                                  ),
                                ),
                              ],
                              if (bill.isSale) ...[
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _ActionTile(
                                    icon: Icons.undo_rounded,
                                    label: l.returnThisBill,
                                    onTap: () =>
                                        context.push('/returns/$billId'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(l.itemsInBill, style: t.titleMedium),
                          const SizedBox(height: 8),
                          CsCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (var i = 0; i < items.length; i++) ...[
                                  _ItemRow(item: items[i]),
                                  if (i != items.length - 1)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Divider(color: c.line, height: 1),
                                    ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          CsCard(
                            child: Column(
                              children: [
                                CsMoneyRow(
                                  l.subtotal,
                                  formatMoney(bill.bill.subtotalPaise),
                                ),
                                if (bill.bill.discountPaise > 0)
                                  CsMoneyRow(
                                    l.discount,
                                    formatMoney(bill.bill.discountPaise),
                                    negative: true,
                                  ),
                                const SizedBox(height: 4),
                                CsDivider(height: 10),
                                const SizedBox(height: 4),
                                CsMoneyRow(
                                  l.total,
                                  formatMoney(bill.bill.totalPaise),
                                  strong: true,
                                ),
                                CsMoneyRow(
                                  bill.isSale ? l.paid : l.refund,
                                  formatMoney(bill.settledPaise),
                                ),
                                if (bill.duePaise > 0)
                                  CsMoneyRow(
                                    l.balance,
                                    formatMoney(bill.duePaise),
                                    tone: c.red,
                                    strong: true,
                                  ),
                              ],
                            ),
                          ),
                          if (bill.isSale && bill.duePaise > 0) ...[
                            const SizedBox(height: 10),
                            CsCta(
                              label: l.collectPayment,
                              icon: Icons.payments_rounded,
                              onPressed: () =>
                                  showCollectPaymentSheet(context, ref, bill),
                            ),
                          ],
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.paymentHistory,
                                  style: t.titleMedium,
                                ),
                              ),
                              Text(
                                l.itemCount(items.length),
                                style: t.labelSmall?.copyWith(color: c.mute),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (payments.isEmpty)
                            CsCard(
                              child: Text(
                                l.noPayments,
                                style: t.bodyMedium?.copyWith(color: c.mute),
                              ),
                            )
                          else
                            CsCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  for (var i = 0; i < payments.length; i++) ...[
                                    _PaymentRow(
                                      payment: payments[i],
                                      isSale: bill.isSale,
                                    ),
                                    if (i != payments.length - 1)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                        child: Divider(
                                          color: c.line,
                                          height: 1,
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          if (bill.bill.originalBillId != null) ...[
                            const SizedBox(height: 10),
                            CsCard(
                              onTap: () => context.push(
                                '/bills/${bill.bill.originalBillId}',
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.arrow_back_rounded,
                                    size: 19,
                                    color: c.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l.originalBill,
                                      style: t.labelLarge,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: c.mute,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (bill.bill.notes.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            CsCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.notes,
                                    style: t.labelSmall?.copyWith(
                                      color: c.mute,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(bill.bill.notes, style: t.bodyMedium),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              '${l.billDate}: ${formatDateTime(bill.bill.billDate)}',
                              style: t.labelSmall?.copyWith(
                                color: c.mute,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BillHero extends StatelessWidget {
  const _BillHero({required this.bill});
  final BillWithMeta bill;
  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final isSale = bill.isSale;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.hero),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            c.primary,
            Color.lerp(c.primary, const Color(0xFF0E2724), 0.5)!,
          ],
        ),
        boxShadow: csShadow(c, strength: 1.1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.hero),
        child: Stack(
          children: [
            const Positioned.fill(child: WeavePattern(opacity: 0.08)),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: WovenBand(height: 8),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        isSale ? l.saleLabel : l.returnLabel,
                        style: t.labelSmall?.copyWith(
                          color: c.onPrimary.withValues(alpha: 0.65),
                          letterSpacing: 0.8,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          isSale ? l.saleLabel : l.returnLabel,
                          style: t.labelSmall?.copyWith(color: c.accent),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatMoney(bill.bill.totalPaise),
                      style: t.displayMedium?.copyWith(
                        color: c.onPrimary,
                        fontSize: 38,
                        height: 1.05,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        isSale
                            ? Icons.person_outline_rounded
                            : Icons.undo_rounded,
                        size: 15,
                        color: c.onPrimary.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          bill.displayParty.isEmpty
                              ? l.walkIn
                              : bill.displayParty,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelMedium?.copyWith(
                            color: c.onPrimary.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        formatDate(bill.bill.billDate),
                        style: t.labelSmall?.copyWith(
                          color: c.onPrimary.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accent = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          decoration: BoxDecoration(
            color: accent ? c.accent : c.card,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: accent ? c.accent : c.line),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 19,
                color: accent ? c.onAccent : c.primary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.labelSmall?.copyWith(
                  color: accent ? c.onAccent : c.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});
  final dynamic item;
  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nameSnapshot as String, style: t.titleSmall),
                const SizedBox(height: 3),
                Text(
                  '${formatQty(item.qtyMilli as int, item.unit as String)} × ${formatMoney(item.unitPricePaise as int)}',
                  style: t.labelSmall?.copyWith(
                    color: c.mute,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatMoney(item.linePaise as int),
            style: t.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment, required this.isSale});
  final dynamic payment;
  final bool isSale;
  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final mode = switch (payment.mode as String) {
      'cash' => l.cash,
      'upi' => l.upi,
      'card' => l.card,
      'exchange' => l.noRefund,
      _ => l.credit,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: payment.direction == 'in' ? c.greenSoft : c.amberSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              payment.direction == 'in'
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded,
              size: 17,
              color: payment.direction == 'in' ? c.green : c.amber,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mode, style: t.titleSmall),
                Text(
                  formatDateTime(payment.paidAt as int),
                  style: t.labelSmall?.copyWith(
                    color: c.mute,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatMoney(payment.amountPaise as int),
            style: t.titleSmall?.copyWith(
              color: payment.direction == 'in' ? c.green : c.amber,
            ),
          ),
        ],
      ),
    );
  }
}
