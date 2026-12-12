import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../bills/bill_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(appSettingsProvider);
    final summary = ref.watch(todaySummaryProvider).value ?? const SalesSummary();
    final modes = ref.watch(todayPaymentModesProvider).value ?? const <String, int>{};
    final customers = ref.watch(partiesProvider('customer')).value ?? const <PartyBalance>[];
    final suppliers = ref.watch(partiesProvider('supplier')).value ?? const <PartyBalance>[];
    final lowStock = ref.watch(lowStockProvider);
    final recent = ref.watch(recentBillsProvider).value ?? const <BillWithMeta>[];
    final products = ref.watch(productsProvider).value ?? const <ProductStock>[];

    final toCollect = customers
        .where((p) => p.hasDue)
        .fold<int>(0, (sum, p) => sum + p.balancePaise);
    final toPay = suppliers
        .where((p) => p.hasDue)
        .fold<int>(0, (sum, p) => sum + p.balancePaise);
    final shopName = settings.shopName.trim().isEmpty
        ? l.yourShop
        : settings.shopName.trim();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 19, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.greeting(DateTime.now().hour),
                      style: t.labelLarge?.copyWith(
                        color: c.mute,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.headlineMedium,
                    ),
                  ],
                ),
              ),
              CsRoundButton(
                icon: Icons.grid_view_rounded,
                label: l.reports,
                onPressed: () => context.push('/reports'),
              ),
              const SizedBox(width: 8),
              CsRoundButton(
                icon: Icons.settings_outlined,
                label: l.settingsTitle,
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: _TodayHero(
            summary: summary,
            modes: modes,
            shopName: shopName,
            onTap: () => context.push('/reports'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 26, Gap.page, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.quickActions, style: t.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.add_rounded,
                      label: l.newSale,
                      sub: l.sell,
                      accent: true,
                      onTap: () => context.go('/sell'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.inventory_2_rounded,
                      label: l.addStock,
                      sub: l.purchase,
                      onTap: () => context.push('/stock/bulk'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.undo_rounded,
                      label: l.returnItems,
                      sub: l.returnsTitle,
                      onTap: () => context.push('/returns'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.insights_rounded,
                      label: l.reports,
                      sub: l.salesReport,
                      onTap: () => context.push('/reports'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (products.isEmpty) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: _FirstProductCard(
              onTap: () => context.push('/stock/new'),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 24, Gap.page, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.needsAttention, style: t.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _AttentionCard(
                      icon: Icons.south_west_rounded,
                      label: l.toCollect,
                      amount: formatMoney(toCollect),
                      tone: c.green,
                      bg: c.greenSoft,
                      onTap: () => context.push('/customers'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _AttentionCard(
                      icon: Icons.north_east_rounded,
                      label: l.toPay,
                      amount: formatMoney(toPay),
                      tone: c.red,
                      bg: c.redSoft,
                      onTap: () => context.push('/suppliers'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (lowStock.isNotEmpty)
                _LowStockBanner(
                  count: lowStock.length,
                  onTap: () => context.go('/stock'),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: c.greenSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, size: 18, color: c.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.noLowStock,
                          style: t.labelMedium?.copyWith(color: c.green),
                        ),
                      ),
                    ],
                  ),
                ),
              if (lowStock.isNotEmpty) ...[
                const SizedBox(height: 14),
                for (final p in lowStock.take(3)) ...[
                  _LowRow(
                    product: p,
                    onTap: () => context.push('/stock/${p.product.id}'),
                  ),
                  const SizedBox(height: 8),
                ],
                if (lowStock.length > 3)
                  TextButton.icon(
                    onPressed: () => context.go('/stock'),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(l.viewStock),
                  ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 18, Gap.page, 0),
          child: CsSectionHeader(
            l.recentBills,
            trailing: l.viewAll,
            onSeeAll: () => context.go('/bills'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: recent.isEmpty
              ? CsEmpty(
                  icon: Icons.receipt_long_outlined,
                  title: l.noBillsYet,
                  body: l.noBillsSub,
                  action: TextButton.icon(
                    onPressed: () => context.go('/sell'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l.newSale),
                  ),
                )
              : Column(
                  children: [
                    for (final b in recent.take(4))
                      BillTile(
                        bill: b,
                        compact: true,
                        onTap: () => context.push('/bills/${b.bill.id}'),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: Gap.bottom),
      ],
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.summary,
    required this.modes,
    required this.shopName,
    required this.onTap,
  });

  final SalesSummary summary;
  final Map<String, int> modes;
  final String shopName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final cash = modes['cash'] ?? 0;
    final upi = modes['upi'] ?? 0;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.hero),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.hero),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                c.primary,
                Color.lerp(c.primary, const Color(0xFF0E2724), 0.55)!,
              ],
            ),
            boxShadow: csShadow(c, strength: 1.2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.hero),
            child: Stack(
              children: [
                const Positioned.fill(child: WeavePattern(opacity: 0.09)),
                const Positioned(top: 0, left: 0, right: 0, child: WovenBand(height: 9)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: c.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l.todaySales,
                                  style: t.labelSmall?.copyWith(
                                    color: c.onPrimary.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_outward_rounded,
                            size: 21,
                            color: c.onPrimary.withValues(alpha: 0.75),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatMoney(summary.salesPaise),
                          style: t.displayMedium?.copyWith(
                            color: c.onPrimary,
                            fontSize: 40,
                            height: 1.05,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        l.billCount(summary.saleCount),
                        style: t.labelMedium?.copyWith(
                          color: c.onPrimary.withValues(alpha: 0.64),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _HeroPayChip(
                                icon: Icons.payments_outlined,
                                label: l.cash,
                                value: formatMoney(cash),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 24,
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                            Expanded(
                              child: _HeroPayChip(
                                icon: Icons.qr_code_rounded,
                                label: l.upi,
                                value: formatMoney(upi),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _HeroPayChip extends StatelessWidget {
  const _HeroPayChip({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.accent),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: t.labelSmall?.copyWith(
                  color: c.onPrimary.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w500,
                  height: 1.1,
                ),
              ),
              Text(
                value,
                style: t.labelMedium?.copyWith(
                  color: c.onPrimary,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
    this.accent = false,
  });
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.card),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: accent ? c.accent : c.card,
            borderRadius: BorderRadius.circular(Radii.card),
            border: Border.all(
              color: accent ? c.accent : c.line.withValues(alpha: 0.8),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent ? Colors.white.withValues(alpha: 0.35) : c.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 21,
                  color: accent ? c.onAccent : c.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(
                        color: accent ? c.onAccent : c.ink,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelSmall?.copyWith(
                        color: accent
                            ? c.onAccent.withValues(alpha: 0.6)
                            : c.mute,
                        fontWeight: FontWeight.w500,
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

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.icon,
    required this.label,
    required this.amount,
    required this.tone,
    required this.bg,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String amount;
  final Color tone;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: tone),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelSmall?.copyWith(
                        color: tone,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 17, color: tone),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  amount,
                  style: t.headlineSmall?.copyWith(color: tone, fontSize: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LowStockBanner extends StatelessWidget {
  const _LowStockBanner({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: c.amberSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 19, color: c.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.lowStockItemsCount(count),
                  style: t.labelMedium?.copyWith(color: c.amber),
                ),
              ),
              Text(
                l.viewStock,
                style: t.labelSmall?.copyWith(
                  color: c.amber,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded, size: 18, color: c.amber),
            ],
          ),
        ),
      ),
    );
  }
}

class _LowRow extends StatelessWidget {
  const _LowRow({required this.product, required this.onTap});
  final ProductStock product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final p = product.product;
    return CsCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          ClothSwatch(seed: p.name, size: 42),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall,
                ),
                Text(
                  p.code.trim().isEmpty ? p.category : p.code,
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
            product.isOut
                ? l.outOfStock
                : formatQty(product.stockMilli, p.unit),
            tone: product.isOut ? TagTone.red : TagTone.amber,
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, size: 18, color: c.mute),
        ],
      ),
    );
  }
}

class _FirstProductCard extends StatelessWidget {
  const _FirstProductCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: c.primary.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.add_rounded, color: c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.addFirstProduct, style: t.titleSmall),
                const SizedBox(height: 3),
                Text(
                  l.addFirstProductSub,
                  style: t.bodySmall?.copyWith(color: c.mute),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: onTap,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ],
      ),
    );
  }
}
