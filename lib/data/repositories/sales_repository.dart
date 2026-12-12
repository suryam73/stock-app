import 'package:drift/drift.dart';

import '../../core/format.dart';
import '../../domain/costing.dart';
import '../db/database.dart';
import '../models.dart';
import 'inventory_repository.dart';

class SalesRepository {
  SalesRepository(this.db) : _inventory = InventoryRepository(db);
  final AppDatabase db;
  final InventoryRepository _inventory;

  // ---------------------------------------------------------------- streams

  Stream<List<BillWithMeta>> watchBills({int limit = 200}) {
    final q = db.customSelect(
      '''
SELECT b.*,
       p.name AS party_name,
       p.phone AS party_phone,
       COALESCE((
         SELECT SUM(pay.amount_paise) FROM payments pay
         WHERE pay.ref_type = 'bill' AND pay.ref_id = b.id
           AND pay.direction = CASE WHEN b.kind = 'sale' THEN 'in' ELSE 'out' END
           AND pay.deleted_at IS NULL
       ), 0) AS paid_paise,
       (SELECT COUNT(*) FROM bill_items bi WHERE bi.bill_id = b.id AND bi.deleted_at IS NULL) AS item_count
FROM bills b
LEFT JOIN parties p ON p.id = b.party_id
WHERE b.deleted_at IS NULL
ORDER BY b.bill_date DESC
LIMIT ?1
''',
      variables: [Variable.withInt(limit)],
      readsFrom: {db.bills, db.billItems, db.payments, db.parties},
    );
    return q.watch().map((rows) => [for (final r in rows) _billFrom(r)]);
  }

  Stream<BillWithMeta?> watchBill(String id) {
    final q = db.customSelect(
      '''
SELECT b.*,
       p.name AS party_name,
       p.phone AS party_phone,
       COALESCE((
         SELECT SUM(pay.amount_paise) FROM payments pay
         WHERE pay.ref_type = 'bill' AND pay.ref_id = b.id
           AND pay.direction = CASE WHEN b.kind = 'sale' THEN 'in' ELSE 'out' END
           AND pay.deleted_at IS NULL
       ), 0) AS paid_paise,
       (SELECT COUNT(*) FROM bill_items bi WHERE bi.bill_id = b.id AND bi.deleted_at IS NULL) AS item_count
FROM bills b
LEFT JOIN parties p ON p.id = b.party_id
WHERE b.deleted_at IS NULL AND b.id = ?1
''',
      variables: [Variable.withString(id)],
      readsFrom: {db.bills, db.billItems, db.payments, db.parties},
    );
    return q.watchSingleOrNull().map((r) => r == null ? null : _billFrom(r));
  }

  Stream<List<BillWithMeta>> watchPartyBills(String partyId) {
    final q = db.customSelect(
      '''
SELECT b.*,
       p.name AS party_name,
       p.phone AS party_phone,
       COALESCE((
         SELECT SUM(pay.amount_paise) FROM payments pay
         WHERE pay.ref_type = 'bill' AND pay.ref_id = b.id
           AND pay.direction = CASE WHEN b.kind = 'sale' THEN 'in' ELSE 'out' END
           AND pay.deleted_at IS NULL
       ), 0) AS paid_paise,
       (SELECT COUNT(*) FROM bill_items bi WHERE bi.bill_id = b.id AND bi.deleted_at IS NULL) AS item_count
FROM bills b
LEFT JOIN parties p ON p.id = b.party_id
WHERE b.deleted_at IS NULL AND b.party_id = ?1
ORDER BY b.bill_date DESC
''',
      variables: [Variable.withString(partyId)],
      readsFrom: {db.bills, db.billItems, db.payments, db.parties},
    );
    return q.watch().map((rows) => [for (final r in rows) _billFrom(r)]);
  }

  Stream<List<BillItemRow>> watchBillItems(String billId) {
    return (db.select(db.billItems)
          ..where((t) => t.billId.equals(billId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Stream<List<PaymentRow>> watchBillPayments(String billId) {
    return (db.select(db.payments)
          ..where(
            (t) =>
                t.refType.equals('bill') &
                t.refId.equals(billId) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.paidAt)]))
        .watch();
  }

  /// Sale line id -> quantity already returned (good or damaged).
  Stream<Map<String, int>> watchReturnedByItem(String originalBillId) {
    final q = db.customSelect(
      '''
SELECT rbi.source_bill_item_id AS item_id,
       COALESCE(SUM(rbi.qty_milli), 0) AS qty
FROM bill_items rbi
JOIN bills r ON r.id = rbi.bill_id
WHERE r.kind = 'return' AND r.original_bill_id = ?1
  AND r.deleted_at IS NULL AND rbi.deleted_at IS NULL
  AND rbi.source_bill_item_id IS NOT NULL
GROUP BY rbi.source_bill_item_id
''',
      variables: [Variable.withString(originalBillId)],
      readsFrom: {db.bills, db.billItems},
    );
    return q.watch().map(
      (rows) => {
        for (final r in rows)
          if (r.read<String?>('item_id') != null)
            r.read<String>('item_id'): r.read<int>('qty'),
      },
    );
  }

  /// Kept for the older party detail screen: product -> returned quantity.
  Stream<Map<String, int>> watchReturnedQty(String originalBillId) {
    final q = db.customSelect(
      '''
SELECT bi.product_id AS product_id, COALESCE(SUM(bi.qty_milli), 0) AS qty
FROM bill_items bi
JOIN bills b ON b.id = bi.bill_id
WHERE b.kind = 'return' AND b.original_bill_id = ?1
  AND b.deleted_at IS NULL AND bi.deleted_at IS NULL
GROUP BY bi.product_id
''',
      variables: [Variable.withString(originalBillId)],
      readsFrom: {db.bills, db.billItems},
    );
    return q.watch().map(
      (rows) => {
        for (final r in rows)
          if (r.read<String?>('product_id') != null)
            r.read<String>('product_id'): r.read<int>('qty'),
      },
    );
  }

  // ---------------------------------------------------------------- writes

  Future<BillRow> createSale(SaleDraft draft) async {
    if (draft.lines.isEmpty) {
      throw ArgumentError('A bill needs at least one item.');
    }
    final now = nowMs();
    final billDate = draft.billDate ?? now;
    final subtotal = draft.lines.fold<int>(0, (sum, l) => sum + l.linePaise);
    final discount = draft.discountPaise.clamp(0, subtotal);
    final total = subtotal - discount;
    final paid = draft.paidPaise.clamp(0, total);
    if (paid < total && draft.partyId == null) {
      throw ArgumentError('Choose a customer to keep a balance.');
    }

    return db.transaction(() async {
      // Check the shop has enough of everything before writing anything.
      final wanted = <String, int>{};
      for (final line in draft.lines) {
        if (line.qtyMilli <= 0) {
          throw ArgumentError('Quantity must be more than zero.');
        }
        wanted[line.productId] = (wanted[line.productId] ?? 0) + line.qtyMilli;
      }
      for (final e in wanted.entries) {
        final stock = await _inventory.stockOf(e.key);
        if (stock < e.value) {
          final name = draft.lines
              .firstWhere((l) => l.productId == e.key)
              .name;
          throw ArgumentError('Not enough stock for $name.');
        }
      }

      final prepared = <({SaleLine line, FifoAllocation fifo})>[];
      for (final line in draft.lines) {
        final fifo = await _inventory.allocateFifoFor(
          line.productId,
          line.qtyMilli,
        );
        if (fifo == null) {
          throw ArgumentError('Not enough stock for ${line.name}.');
        }
        prepared.add((line: line, fifo: fifo));
      }

      final id = newId();
      final billNo = await _nextNo('sale', billDate);
      await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              id: id,
              billNo: billNo,
              kind: 'sale',
              partyId: Value(draft.partyId),
              billDate: billDate,
              subtotalPaise: subtotal,
              discountPaise: Value(discount),
              totalPaise: total,
              notes: Value(draft.notes.trim()),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (final p in prepared) {
        final line = p.line;
        final itemId = newId();
        await db
            .into(db.billItems)
            .insert(
              BillItemsCompanion.insert(
                id: itemId,
                billId: id,
                productId: Value(line.productId),
                nameSnapshot: line.name,
                unit: Value(line.unit),
                qtyMilli: line.qtyMilli,
                unitPricePaise: line.unitPricePaise,
                costPaise: Value(p.fifo.unitCostPaise),
                costTotalPaise: Value(p.fifo.costPaise),
                linePaise: line.linePaise,
                createdAt: now,
                updatedAt: now,
              ),
            );
        var seq = 0;
        for (final slice in p.fifo.slices) {
          await db
              .into(db.billItemAllocations)
              .insert(
                BillItemAllocationsCompanion.insert(
                  id: newId(),
                  billItemId: itemId,
                  productId: line.productId,
                  qtyMilli: slice.qtyMilli,
                  unitCostPaise: slice.unitCostPaise,
                  seq: Value(seq++),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
        await db
            .into(db.stockMoves)
            .insert(
              StockMovesCompanion.insert(
                id: newId(),
                productId: line.productId,
                kind: 'sale',
                qtyMilli: -line.qtyMilli,
                createdAt: now,
                updatedAt: now,
                costPaise: Value(p.fifo.unitCostPaise),
                refType: const Value('bill'),
                refId: Value(id),
                movedAt: billDate,
                notes: Value('Bill $billNo'),
              ),
            );
      }
      if (paid > 0) {
        await _insertPayment(
          partyId: draft.partyId,
          refType: 'bill',
          refId: id,
          direction: 'in',
          amountPaise: paid,
          mode: draft.paymentMode,
          paidAt: billDate,
          notes: 'Bill $billNo',
        );
      }
      return (db.select(db.bills)..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<BillRow> createReturn(ReturnDraft draft) async {
    if (draft.lines.isEmpty) {
      throw ArgumentError('Choose at least one item to return.');
    }
    final now = nowMs();
    final original = await (db.select(
      db.bills,
    )..where((t) => t.id.equals(draft.originalBillId))).getSingle();
    if (original.kind != 'sale') {
      throw ArgumentError('Only a sale bill can be returned.');
    }
    final saleItems = await (db.select(db.billItems)
          ..where(
            (t) =>
                t.billId.equals(original.id) & t.deletedAt.isNull(),
          ))
        .get();
    final byId = {for (final i in saleItems) i.id: i};
    final total = draft.lines.fold<int>(0, (sum, l) => sum + l.linePaise);
    final partyId = draft.partyId ?? original.partyId;
    if (total <= 0) {
      throw ArgumentError('Return quantity must be more than zero.');
    }

    return db.transaction(() async {
      final id = newId();
      final billNo = await _nextNo('return', now);
      await db
          .into(db.bills)
          .insert(
            BillsCompanion.insert(
              id: id,
              billNo: billNo,
              kind: 'return',
              originalBillId: Value(original.id),
              partyId: Value(partyId),
              billDate: now,
              subtotalPaise: total,
              totalPaise: total,
              notes: Value(draft.notes.trim()),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (final line in draft.lines) {
        final source = byId[line.billItemId];
        if (source == null) {
          throw ArgumentError('That item is not on this bill.');
        }
        if (line.qtyMilli <= 0) {
          throw ArgumentError('Return quantity must be more than zero.');
        }
        final allocations =
            await (db.select(db.billItemAllocations)
                  ..where((t) => t.billItemId.equals(source.id))
                  ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
                .get();
        final available = <CostSlice>[];
        for (final a in allocations) {
          final left = a.qtyMilli - a.returnedMilli;
          if (left > 0) {
            available.add(
              CostSlice(
                qtyMilli: left,
                unitCostPaise: a.unitCostPaise,
                ref: a.id,
              ),
            );
          }
        }
        final availableQty = available.fold<int>(0, (s, a) => s + a.qtyMilli);
        if (line.qtyMilli > availableQty) {
          throw ArgumentError(
            'Only ${availableQty / 1000} can be returned for ${source.nameSnapshot}.',
          );
        }
        final good = line.condition != 'damaged';
        final taken = takeBackFromSlices(
          available,
          line.qtyMilli,
          good: good,
        );

        var leftToMark = line.qtyMilli;
        for (final a in allocations.reversed) {
          if (leftToMark <= 0) break;
          final free = a.qtyMilli - a.returnedMilli;
          if (free <= 0) continue;
          final take = free < leftToMark ? free : leftToMark;
          await (db.update(db.billItemAllocations)
                ..where((t) => t.id.equals(a.id)))
              .write(
                BillItemAllocationsCompanion(
                  returnedMilli: Value(a.returnedMilli + take),
                  damagedMilli: Value(
                    a.damagedMilli + (good ? 0 : take),
                  ),
                  updatedAt: Value(now),
                  syncStatus: const Value('pending'),
                ),
              );
          leftToMark -= take;
        }

        await db
            .into(db.billItems)
            .insert(
              BillItemsCompanion.insert(
                id: newId(),
                billId: id,
                productId: Value(source.productId),
                sourceBillItemId: Value(source.id),
                nameSnapshot: source.nameSnapshot,
                unit: Value(source.unit),
                qtyMilli: line.qtyMilli,
                unitPricePaise: line.unitPricePaise,
                costPaise: Value(source.costPaise),
                costTotalPaise: Value(good ? taken.costPaise : 0),
                linePaise: line.linePaise,
                condition: Value(good ? 'good' : 'damaged'),
                createdAt: now,
                updatedAt: now,
              ),
            );

        if (good) {
          for (final slice in taken.slices) {
            await db
                .into(db.stockMoves)
                .insert(
                  StockMovesCompanion.insert(
                    id: newId(),
                    productId: source.productId!,
                    kind: 'return',
                    qtyMilli: slice.qtyMilli,
                    createdAt: now,
                    updatedAt: now,
                    costPaise: Value(slice.unitCostPaise),
                    refType: const Value('bill'),
                    refId: Value(id),
                    movedAt: now,
                    notes: Value('Return $billNo'),
                  ),
                );
          }
        } else {
          // Keep a zero-quantity marker so the shop can see the damaged piece
          // in the history without putting it back on the shelf.
          await db
              .into(db.stockMoves)
              .insert(
                StockMovesCompanion.insert(
                  id: newId(),
                  productId: source.productId!,
                  kind: 'damaged',
                  qtyMilli: 0,
                  createdAt: now,
                  updatedAt: now,
                  costPaise: Value(source.costPaise),
                  refType: const Value('bill'),
                  refId: Value(id),
                  movedAt: now,
                  notes: Value('Damaged return $billNo'),
                ),
              );
        }
      }
      final mode = switch (draft.refundMode) {
        'cash' => 'cash',
        'upi' => 'upi',
        _ => null,
      };
      if (mode != null) {
        await _insertPayment(
          partyId: partyId,
          refType: 'bill',
          refId: id,
          direction: 'out',
          amountPaise: total,
          mode: mode,
          paidAt: now,
          notes: 'Refund $billNo',
        );
      }
      return (db.select(db.bills)..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<void> collectBillPayment(
    String billId,
    int amountPaise,
    String mode,
    String notes,
  ) async {
    final bill = await (db.select(
      db.bills,
    )..where((t) => t.id.equals(billId))).getSingle();
    if (amountPaise <= 0) return;
    final paidRow = await db
        .customSelect(
          "SELECT COALESCE(SUM(amount_paise), 0) AS p FROM payments WHERE ref_type = 'bill' AND ref_id = ?1 AND direction = 'in' AND deleted_at IS NULL",
          variables: [Variable.withString(billId)],
        )
        .getSingle();
    final due = (bill.totalPaise - (paidRow.read<int>('p'))).clamp(
      0,
      bill.totalPaise,
    );
    final amount = amountPaise.clamp(0, due);
    if (amount <= 0) return;
    await _insertPayment(
      partyId: bill.partyId,
      refType: 'bill',
      refId: bill.id,
      direction: 'in',
      amountPaise: amount,
      mode: mode,
      paidAt: nowMs(),
      notes: notes,
    );
  }

  Future<void> recordPartyPayment({
    required String partyId,
    required int amountPaise,
    required String mode,
    required String notes,
    String? refType,
    String? refId,
  }) async {
    if (amountPaise <= 0) return;
    final party = await (db.select(
      db.parties,
    )..where((t) => t.id.equals(partyId))).getSingle();
    await _insertPayment(
      partyId: partyId,
      refType: refType,
      refId: refId,
      direction: party.kind == 'customer' ? 'in' : 'out',
      amountPaise: amountPaise,
      mode: mode,
      paidAt: nowMs(),
      notes: notes,
    );
  }

  Future<void> _insertPayment({
    required String? partyId,
    required String? refType,
    required String? refId,
    required String direction,
    required int amountPaise,
    required String mode,
    required int paidAt,
    required String notes,
  }) async {
    final now = nowMs();
    await db
        .into(db.payments)
        .insert(
          PaymentsCompanion.insert(
            id: newId(),
            partyId: Value(partyId),
            refType: Value(refType),
            refId: Value(refId),
            direction: direction,
            amountPaise: amountPaise,
            mode: Value(mode),
            paidAt: paidAt,
            notes: Value(notes),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<String> _nextNo(String kind, int atMs) async {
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
          'SELECT COUNT(*) AS c FROM bills WHERE kind = ?1 AND bill_date >= ?2 AND bill_date < ?3',
          variables: [
            Variable.withString(kind),
            Variable.withInt(start),
            Variable.withInt(end),
          ],
        )
        .getSingle();
    final n = (row.read<int>('c')) + 1;
    final prefix = kind == 'sale' ? 'S' : 'R';
    return '$prefix-$key-${n.toString().padLeft(3, '0')}';
  }

  BillWithMeta _billFrom(dynamic row) {
    return BillWithMeta(
      bill: db.bills.map(row.data),
      paidPaise: row.read<int>('paid_paise'),
      itemCount: row.read<int>('item_count'),
      partyName: row.read<String?>('party_name'),
      partyPhone: row.read<String?>('party_phone'),
    );
  }
}
