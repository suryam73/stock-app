import 'package:drift/drift.dart';

import '../db/database.dart';
import '../models.dart';

class ReportsRepository {
  ReportsRepository(this.db);
  final AppDatabase db;

  Stream<SalesSummary> watchSalesSummary(int fromMs, int toMs) {
    final q = db.customSelect(
      '''
SELECT
  COALESCE((SELECT SUM(b.total_paise) FROM bills b
    WHERE b.deleted_at IS NULL AND b.kind = 'sale'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS sales,
  COALESCE((SELECT SUM(b.total_paise) FROM bills b
    WHERE b.deleted_at IS NULL AND b.kind = 'return'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS returns,
  COALESCE((SELECT COUNT(*) FROM bills b
    WHERE b.deleted_at IS NULL AND b.kind = 'sale'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS sale_count,
  COALESCE((SELECT COUNT(*) FROM bills b
    WHERE b.deleted_at IS NULL AND b.kind = 'return'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS return_count,
  COALESCE((SELECT SUM(bi.qty_milli) FROM bill_items bi
    JOIN bills b ON b.id = bi.bill_id
    WHERE b.deleted_at IS NULL AND b.kind = 'sale'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS items_sold,
  COALESCE((SELECT SUM(bi.qty_milli) FROM bill_items bi
    JOIN bills b ON b.id = bi.bill_id
    WHERE b.deleted_at IS NULL AND b.kind = 'return'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS items_returned,
  COALESCE((SELECT SUM(bi.cost_total_paise)
    FROM bill_items bi JOIN bills b ON b.id = bi.bill_id
    WHERE b.deleted_at IS NULL AND b.kind = 'sale'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS cost_sold,
  COALESCE((SELECT SUM(bi.cost_total_paise)
    FROM bill_items bi JOIN bills b ON b.id = bi.bill_id
    WHERE b.deleted_at IS NULL AND b.kind = 'return'
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS cost_returned,
  COALESCE((SELECT SUM(pay.amount_paise) FROM payments pay
    JOIN bills b ON b.id = pay.ref_id
    WHERE pay.ref_type = 'bill' AND pay.direction = 'in'
      AND pay.deleted_at IS NULL AND b.kind = 'sale' AND b.deleted_at IS NULL
      AND b.bill_date >= ?1 AND b.bill_date < ?2), 0) AS settled,
  COALESCE((SELECT SUM(e.amount_paise) FROM expenses e
    WHERE e.deleted_at IS NULL
      AND e.spent_at >= ?1 AND e.spent_at < ?2), 0) AS expenses
''',
      variables: [Variable.withInt(fromMs), Variable.withInt(toMs)],
      readsFrom: {db.bills, db.billItems, db.payments, db.expenses},
    );
    return q.watch().map((rows) {
      final r = rows.first;
      int v(String c) => r.read<int>(c);
      final sales = v('sales');
      final settled = v('settled');
      final credit = (sales - settled).clamp(0, sales);
      return SalesSummary(
        salesPaise: sales,
        returnsPaise: v('returns'),
        saleCount: v('sale_count'),
        returnCount: v('return_count'),
        itemsSoldMilli: v('items_sold'),
        itemsReturnedMilli: v('items_returned'),
        costSoldPaise: v('cost_sold'),
        costReturnedPaise: v('cost_returned'),
        settledPaise: settled,
        creditPaise: credit,
        expensesPaise: v('expenses'),
      );
    });
  }

  Stream<int> watchPurchaseTotal(int fromMs, int toMs) {
    final q = db.customSelect(
      '''SELECT COALESCE(SUM(total_paise), 0) AS total FROM purchases
         WHERE deleted_at IS NULL AND purchase_date >= ?1 AND purchase_date < ?2''',
      variables: [Variable.withInt(fromMs), Variable.withInt(toMs)],
      readsFrom: {db.purchases},
    );
    return q.watchSingle().map((r) => r.read<int>('total'));
  }

  Stream<Map<String, int>> watchPaymentModes(int fromMs, int toMs) {
    final q = db.customSelect(
      '''
SELECT pay.mode AS mode, COALESCE(SUM(pay.amount_paise), 0) AS amount
FROM payments pay
JOIN bills b ON b.id = pay.ref_id
WHERE pay.ref_type = 'bill' AND pay.direction = 'in'
  AND pay.deleted_at IS NULL AND b.kind = 'sale' AND b.deleted_at IS NULL
  AND b.bill_date >= ?1 AND b.bill_date < ?2
GROUP BY pay.mode
''',
      variables: [Variable.withInt(fromMs), Variable.withInt(toMs)],
      readsFrom: {db.payments, db.bills},
    );
    return q.watch().map(
      (rows) => {
        for (final r in rows)
          r.read<String>('mode'): r.read<int>('amount'),
      },
    );
  }

  Stream<List<TopProduct>> watchTopProducts(int fromMs, int toMs) {
    final q = db.customSelect(
      '''
SELECT bi.name_snapshot AS name, bi.unit AS unit,
  COALESCE(SUM(CASE WHEN b.kind = 'sale' THEN bi.qty_milli ELSE -bi.qty_milli END), 0) AS qty,
  COALESCE(SUM(CASE WHEN b.kind = 'sale' THEN bi.line_paise ELSE -bi.line_paise END), 0) AS revenue
FROM bill_items bi
JOIN bills b ON b.id = bi.bill_id
WHERE b.deleted_at IS NULL AND bi.deleted_at IS NULL
  AND b.bill_date >= ?1 AND b.bill_date < ?2
GROUP BY bi.product_id, bi.name_snapshot
HAVING qty <> 0
ORDER BY revenue DESC
LIMIT 8
''',
      variables: [Variable.withInt(fromMs), Variable.withInt(toMs)],
      readsFrom: {db.bills, db.billItems},
    );
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          TopProduct(
            name: r.read<String>('name'),
            unit: r.read<String?>('unit') ?? 'm',
            qtyMilli: r.read<int>('qty'),
            revenuePaise: r.read<int>('revenue'),
          ),
      ],
    );
  }

  Stream<StockSummary> watchStockSummary() {
    final q = db.customSelect(
      '''
SELECT
  COUNT(*) AS total_products,
  COALESCE(SUM(CASE WHEN stock_milli > 0 AND low_stock_milli > 0 AND stock_milli <= low_stock_milli THEN 1 ELSE 0 END), 0) AS low_count,
  COALESCE(SUM(CASE WHEN stock_milli <= 0 THEN 1 ELSE 0 END), 0) AS out_count,
  COALESCE(SUM(CASE WHEN stock_milli > 0 THEN CAST(ROUND(stock_milli * purchase_paise / 1000.0) AS INTEGER) ELSE 0 END), 0) AS value_paise,
  COALESCE(SUM(stock_milli), 0) AS total_qty
FROM (
  SELECT p.id, p.purchase_paise, p.low_stock_milli,
    COALESCE(SUM(m.qty_milli), 0) AS stock_milli
  FROM products p
  LEFT JOIN stock_moves m ON m.product_id = p.id AND m.deleted_at IS NULL
  WHERE p.deleted_at IS NULL AND p.active = 1
  GROUP BY p.id
)
''',
      readsFrom: {db.products, db.stockMoves},
    );
    return q.watch().map((rows) {
      final r = rows.first;
      int v(String c) => r.read<int>(c);
      return StockSummary(
        totalProducts: v('total_products'),
        lowStockCount: v('low_count'),
        outOfStockCount: v('out_count'),
        stockValuePaise: v('value_paise'),
        totalQtyMilli: v('total_qty'),
      );
    });
  }
}
