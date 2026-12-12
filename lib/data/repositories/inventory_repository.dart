import 'package:drift/drift.dart';

import '../../core/format.dart';
import '../../domain/costing.dart';
import '../db/database.dart';
import '../models.dart';

class InventoryRepository {
  InventoryRepository(this.db);
  final AppDatabase db;

  Stream<List<ProductStock>> watchProducts({bool includeInactive = false}) {
    final extra = includeInactive ? '' : 'AND p.active = 1';
    final q = db.customSelect(
      '''
SELECT p.*, COALESCE(SUM(m.qty_milli), 0) AS stock_milli
FROM products p
LEFT JOIN stock_moves m ON m.product_id = p.id AND m.deleted_at IS NULL
WHERE p.deleted_at IS NULL $extra
GROUP BY p.id
ORDER BY p.name COLLATE NOCASE
''',
      readsFrom: {db.products, db.stockMoves},
    );
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          ProductStock(
            product: db.products.map(r.data),
            stockMilli: r.read<int>('stock_milli'),
          ),
      ],
    );
  }

  Stream<ProductStock?> watchProduct(String id) {
    final q = db.customSelect(
      '''
SELECT p.*, COALESCE(SUM(m.qty_milli), 0) AS stock_milli
FROM products p
LEFT JOIN stock_moves m ON m.product_id = p.id AND m.deleted_at IS NULL
WHERE p.deleted_at IS NULL AND p.id = ?1
GROUP BY p.id
''',
      variables: [Variable.withString(id)],
      readsFrom: {db.products, db.stockMoves},
    );
    return q.watchSingleOrNull().map((r) {
      if (r == null) return null;
      return ProductStock(
        product: db.products.map(r.data),
        stockMilli: r.read<int>('stock_milli'),
      );
    });
  }

  Stream<List<String>> watchCategories() {
    final q = db.customSelect(
      "SELECT DISTINCT category FROM products WHERE deleted_at IS NULL AND active = 1 AND category <> '' ORDER BY category COLLATE NOCASE",
      readsFrom: {db.products},
    );
    return q.watch().map(
      (rows) => [for (final r in rows) r.read<String>('category')],
    );
  }

  Stream<List<StockMoveRow>> watchMoves(String productId, {int limit = 80}) {
    return (db.select(db.stockMoves)
          ..where((t) => t.productId.equals(productId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.movedAt)])
          ..limit(limit))
        .watch();
  }

  Future<ProductRow> saveProduct(ProductDraft d) async {
    final now = nowMs();
    return db.transaction(() async {
      final id = d.id ?? newId();
      if (d.id == null) {
        await db
            .into(db.products)
            .insert(
              ProductsCompanion.insert(
                id: id,
                name: d.name.trim(),
                createdAt: now,
                updatedAt: now,
                code: Value(d.code.trim()),
                category: Value(
                  d.category.trim().isEmpty ? 'Cloth' : d.category.trim(),
                ),
                colorName: Value(d.colorName.trim()),
                unit: Value(d.unit),
                purchasePaise: Value(d.purchasePaise),
                salePaise: Value(d.salePaise),
                lowStockMilli: Value(d.lowStockMilli),
                notes: Value(d.notes.trim()),
              ),
            );
        if (d.openingStockMilli > 0) {
          await db
              .into(db.stockMoves)
              .insert(
                StockMovesCompanion.insert(
                  id: newId(),
                  productId: id,
                  kind: 'opening',
                  qtyMilli: d.openingStockMilli,
                  createdAt: now,
                  updatedAt: now,
                  costPaise: Value(d.purchasePaise),
                  movedAt: now,
                  notes: const Value('Opening stock'),
                ),
              );
        }
      } else {
        await (db.update(
          db.products,
        )..where((t) => t.id.equals(d.id!))).write(
          ProductsCompanion(
            name: Value(d.name.trim()),
            code: Value(d.code.trim()),
            category: Value(
              d.category.trim().isEmpty ? 'Cloth' : d.category.trim(),
            ),
            colorName: Value(d.colorName.trim()),
            unit: Value(d.unit),
            purchasePaise: Value(d.purchasePaise),
            salePaise: Value(d.salePaise),
            lowStockMilli: Value(d.lowStockMilli),
            notes: Value(d.notes.trim()),
            updatedAt: Value(now),
            syncStatus: const Value('pending'),
          ),
        );
      }
      return (db.select(
        db.products,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<void> deactivateProduct(String id) async {
    await (db.update(db.products)..where((t) => t.id.equals(id))).write(
      ProductsCompanion(
        active: const Value(false),
        updatedAt: Value(nowMs()),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<int> stockOf(String productId) async {
    final row = await db
        .customSelect(
          'SELECT COALESCE(SUM(qty_milli), 0) AS q FROM stock_moves WHERE product_id = ?1 AND deleted_at IS NULL',
          variables: [Variable.withString(productId)],
        )
        .getSingle();
    return row.read<int>('q');
  }

  Future<void> adjustStock(
    String productId,
    int countedMilli,
    String reason,
  ) async {
    final current = await stockOf(productId);
    final delta = countedMilli - current;
    if (delta == 0) return;
    final product = await (db.select(
      db.products,
    )..where((t) => t.id.equals(productId))).getSingle();
    final now = nowMs();
    await db
        .into(db.stockMoves)
        .insert(
          StockMovesCompanion.insert(
            id: newId(),
            productId: productId,
            kind: 'adjust',
            qtyMilli: delta,
            createdAt: now,
            updatedAt: now,
            costPaise: Value(product.purchasePaise),
            movedAt: now,
            notes: Value(reason.trim()),
          ),
        );
  }

  /// Replays every stock movement for the product and returns the next FIFO
  /// slices. Returns null when there is not enough stock.
  Future<FifoAllocation?> allocateFifoFor(
    String productId,
    int qtyMilli,
  ) async {
    final moves =
        await (db.select(db.stockMoves)
              ..where(
                (t) => t.productId.equals(productId) & t.deletedAt.isNull(),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.movedAt),
                (t) => OrderingTerm.asc(t.createdAt),
              ]))
            .get();
    final lots = <CostLot>[];
    for (final m in moves) {
      if (m.qtyMilli > 0) {
        lots.add(
          CostLot(
            qtyMilli: m.qtyMilli,
            unitCostPaise: m.costPaise,
            ref: m.id,
          ),
        );
      } else if (m.qtyMilli < 0) {
        var left = -m.qtyMilli;
        while (left > 0 && lots.isNotEmpty) {
          final first = lots.first;
          if (first.qtyMilli <= left) {
            left -= first.qtyMilli;
            lots.removeAt(0);
          } else {
            lots[0] = CostLot(
              qtyMilli: first.qtyMilli - left,
              unitCostPaise: first.unitCostPaise,
              ref: first.ref,
            );
            left = 0;
          }
        }
      }
    }
    return allocateFifo(lots, qtyMilli);
  }

  Future<void> addStock(
    String productId,
    int qtyMilli,
    int costPaise,
    String notes,
    String refType,
    String refId,
  ) async {
    final now = nowMs();
    await db
        .into(db.stockMoves)
        .insert(
          StockMovesCompanion.insert(
            id: newId(),
            productId: productId,
            kind: 'purchase',
            qtyMilli: qtyMilli,
            createdAt: now,
            updatedAt: now,
            costPaise: Value(costPaise),
            refType: Value(refType),
            refId: Value(refId),
            movedAt: now,
            notes: Value(notes),
          ),
        );
  }
}
