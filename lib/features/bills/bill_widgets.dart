import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/models.dart';

CsTag billStatusTag(BuildContext context, BillWithMeta b) {
  final l = context.l;
  if (b.isSale) {
    if (b.isFullySettled) return CsTag(l.paidTag, tone: TagTone.green);
    if (b.isPartPaid) return CsTag(l.partialTag, tone: TagTone.amber);
    return CsTag(l.creditTag, tone: TagTone.red);
  }
  if (b.isFullySettled) return CsTag(l.refundedTag, tone: TagTone.indigo);
  return CsTag(l.dueTag, tone: TagTone.amber);
}

class BillTile extends StatelessWidget {
  const BillTile({super.key, required this.bill, this.onTap, this.compact = false});

  final BillWithMeta bill;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final l = context.l;
    final party = bill.displayParty;
    final title = bill.isSale
        ? (party.isEmpty ? l.walkIn : party)
        : '${l.returnLabel} · ${party.isEmpty ? l.walkIn : party}';
    return CsCard(
      onTap: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: compact ? 12 : 14,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: bill.isSale ? c.primarySoft : c.accentSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              bill.isSale ? Icons.receipt_long_rounded : Icons.undo_rounded,
              color: bill.isSale ? c.primary : c.amber,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 6),
                    billStatusTag(context, bill),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${bill.bill.billNo} · ${formatDateShort(bill.bill.billDate)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelSmall?.copyWith(
                          color: c.mute,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatMoney(bill.bill.totalPaise),
                      style: t.titleSmall?.copyWith(
                        color: bill.isSale ? c.ink : c.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
