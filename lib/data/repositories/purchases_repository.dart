import 'package:drift/drift.dart';

import '../../core/format.dart';
import '../../domain/costing.dart';
import '../db/database.dart';
import '../models.dart';

class PurchasesRepository {
  PurchasesRepository(this.db);
  final AppDatabase db;

  Stream<List<PurchaseWithMeta>> watchPurchases({String? supplierId}) {
    final filter = supplierId == null ? '' : 'AND pu.supplier_id = ?1';
    final q = db.customSelect(
      '''
SELECT pu.*,
  p.name AS supplier_name,
  COALESCE((
    SELECT SUM(pay.amount_paise) FROM payments pay
    WHERE pay.ref_type = 'purchase' AND pay.ref_id = pu.id
      AND pay.direction = 'out' AND pay.deleted_at IS NULL
  ), 0) AS paid_paise,
  (SELECT COUNT(*) FROM purchase_items pi WHERE pi.purchase_id = pu.id AND pi.deleted_at IS NULL) AS item_count
FROM purchases pu
LEFT JOIN parties p ON p.id = pu.supplier_id
WHERE pu.deleted_at IS NULL $filter
ORDER BY pu.purchase_date DESC
''',
      variables: supplierId == null ? [] : [Variable.withString(supplierId)],
      readsFrom: {
        db.purchases,
        db.purchaseItems,
        db.payments,
        db.parties,
      },
    );
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          PurchaseWithMeta(
            purchase: db.purchases.map(r.data),
            paidPaise: r.read<int>('paid_paise'),
            itemCount: r.read<int>('item_count'),
            supplierName: r.read<String?>('supplier_name'),
          ),
      ],
    );
  }

  Stream<PurchaseWithMeta?> watchPurchase(String id) {
    final q = db.customSelect(
      '''
SELECT pu.*,
  p.name AS supplier_name,
  COALESCE((
    SELECT SUM(pay.amount_paise) FROM payments pay
    WHERE pay.ref_type = 'purchase' AND pay.ref_id = pu.id
      AND pay.direction = 'out' AND pay.deleted_at IS NULL
  ), 0) AS paid_paise,
  (SELECT COUNT(*) FROM purchase_items pi WHERE pi.purchase_id = pu.id AND pi.deleted_at IS NULL) AS item_count
FROM purchases pu
LEFT JOIN parties p ON p.id = pu.supplier_id
WHERE pu.deleted_at IS NULL AND pu.id = ?1
''',
      variables: [Variable.withString(id)],
      readsFrom: {
        db.purchases,
        db.purchaseItems,
        db.payments,
        db.parties,
      },
    );
    return q.watchSingleOrNull().map(
      (r) => r == null
          ? null
          : PurchaseWithMeta(
              purchase: db.purchases.map(r.data),
              paidPaise: r.read<int>('paid_paise'),
              itemCount: r.read<int>('item_count'),
              supplierName: r.read<String?>('supplier_name'),
            ),
    );
  }

  Stream<List<PurchaseItemRow>> watchPurchaseItems(String purchaseId) {
    return (db.select(db.purchaseItems)
          ..where(
            (t) => t.purchaseId.equals(purchaseId) & t.deletedAt.isNull(),
          ))
        .watch();
  }

  Future<PurchaseRow> savePurchase(PurchaseDraft draft) async {
    if (draft.lines.isEmpty) {
      throw ArgumentError('Add at least one product.');
    }
    final now = nowMs();
    final itemTotals = [for (final l in draft.lines) l.linePaise];
    final itemTotal = itemTotals.fold<int>(0, (s, v) => s + v);
    final extra = draft.extraPaise < 0 ? 0 : draft.extraPaise;
    final extraShares = spreadExtraPaise(itemTotals, extra);
    final total = itemTotal + extra;
    if (draft.paidNowPaise > 0 && draft.supplierId == null) {
      // A cash purchase with no supplier is still allowed; the payment has
      // no party. This is common for a one-off cash buy.
    }

    return db.transaction(() async {
      final id = newId();
      final purchaseNo = await _nextNo(draft.purchaseDate);
      await db
          .into(db.purchases)
          .insert(
            PurchasesCompanion.insert(
              id: id,
              purchaseNo: purchaseNo,
              supplierId: Value(draft.supplierId),
              purchaseDate: draft.purchaseDate,
              totalPaise: total,
              extraPaise: Value(extra),
              notes: Value(draft.notes.trim()),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (var i = 0; i < draft.lines.length; i++) {
        final l = draft.lines[i];
        final landedLine = l.linePaise + extraShares[i];
        final landedUnit = perUnitPaise(landedLine, l.qtyMilli);
        await db
            .into(db.purchaseItems)
            .insert(
              PurchaseItemsCompanion.insert(
                id: newId(),
                purchaseId: id,
                productId: l.productId,
                nameSnapshot: l.name,
                unit: Value(l.unit),
                qtyMilli: l.qtyMilli,
                costPaise: landedUnit,
                linePaise: landedLine,
                createdAt: now,
                updatedAt: now,
              ),
            );
        await db
            .into(db.stockMoves)
            .insert(
              StockMovesCompanion.insert(
                id: newId(),
                productId: l.productId,
                kind: 'purchase',
                qtyMilli: l.qtyMilli,
                createdAt: now,
                updatedAt: now,
                costPaise: Value(landedUnit),
                refType: const Value('purchase'),
                refId: Value(id),
                movedAt: draft.purchaseDate,
                notes: Value('Purchase $purchaseNo'),
              ),
            );
        // Keep the product's buying price current for future profit figures.
        await (db.update(
          db.products,
        )..where((t) => t.id.equals(l.productId))).write(
          ProductsCompanion(
            purchasePaise: Value(landedUnit),
            updatedAt: Value(now),
            syncStatus: const Value('pending'),
          ),
        );
      }
      final paid = draft.paidNowPaise.clamp(0, total);
      if (paid > 0) {
        await db
            .into(db.payments)
            .insert(
              PaymentsCompanion.insert(
                id: newId(),
                partyId: Value(draft.supplierId),
                refType: const Value('purchase'),
                refId: Value(id),
                direction: 'out',
                amountPaise: paid,
                mode: Value(draft.paymentMode),
                paidAt: draft.purchaseDate,
                notes: Value('Purchase $purchaseNo'),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
      return (db.select(
        db.purchases,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<String> _nextNo(int atMs) async {
    final d = DateTime.fromMillisecondsSinceEpoch(atMs).toLocal();
    final key =
        '${d.year.toString().substring(2)}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    final start = DateTime(d.year, d.month, d.day)
        .toUtc()
        .millisecondsSinceEpoch;
    final end = DateTime(d.year, d.month, d.day + 1)
        .toUtc()
        .millisecondsSinceEpoch;
    final row = await db
        .customSelect(
          'SELECT COUNT(*) AS c FROM purchases WHERE purchase_date >= ?1 AND purchase_date < ?2',
          variables: [Variable.withInt(start), Variable.withInt(end)],
        )
        .getSingle();
    final n = (row.read<int>('c')) + 1;
    return 'P-$key-${n.toString().padLeft(3, '0')}';
  }
}
