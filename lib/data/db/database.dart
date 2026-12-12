import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    AppPrefs,
    Products,
    Parties,
    Bills,
    BillItems,
    BillItemAllocations,
    Payments,
    StockMoves,
    Purchases,
    PurchaseItems,
    Expenses,
    SyncMeta,
    // New tables per AGENTS.md (schema v3)
    Business,
    AppUser,
    Product2,
    Variant,
    StockBatch,
    SyncQueue,
    SyncState,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(
    name: 'cloth_stock',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(billItems, billItems.costTotalPaise);
        await m.addColumn(billItems, billItems.condition);
        await m.addColumn(billItems, billItems.sourceBillItemId);
        await m.addColumn(purchases, purchases.extraPaise);
        await m.createTable(billItemAllocations);
        await m.createTable(expenses);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_allocations_item ON bill_item_allocations (bill_item_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses (spent_at)',
        );
      }
      if (from < 3) {
        // Add device_id to existing SyncColumns tables (they already have it via the mixin,
        // but existing rows need the column). Drift adds the column automatically when
        // the table is recreated; for existing tables we add it explicitly.
        await customStatement(
          'ALTER TABLE app_prefs ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE products ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE parties ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE bills ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE bill_items ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE bill_item_allocations ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE payments ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE stock_moves ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE purchases ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE purchase_items ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE expenses ADD COLUMN device_id TEXT',
        );
        await customStatement(
          'ALTER TABLE sync_meta ADD COLUMN device_id TEXT',
        );

        // Create new v3 tables via raw SQL.
        await _createV3Tables();

        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_business_device ON business (device_id, sync_status)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_app_user_uid ON app_user (uid)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_variant_product ON variant (product_id, active)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_batch_purchase ON stock_batch (purchase_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_batch_variant ON stock_batch (variant_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_sync_queue_status ON sync_queue (sync_status, attempt_count)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_sync_state_collection ON sync_state (collection)',
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createIndexes() async {
    const stmts = [
      'CREATE INDEX idx_products_name ON products (active, name)',
      'CREATE INDEX idx_products_code ON products (code)',
      'CREATE INDEX idx_parties_kind_name ON parties (kind, name)',
      'CREATE INDEX idx_parties_phone ON parties (phone)',
      'CREATE INDEX idx_bills_date ON bills (bill_date)',
      'CREATE INDEX idx_bills_kind_date ON bills (kind, bill_date)',
      'CREATE INDEX idx_bills_party ON bills (party_id)',
      'CREATE INDEX idx_bill_items_bill ON bill_items (bill_id)',
      'CREATE INDEX idx_bill_items_product ON bill_items (product_id)',
      'CREATE INDEX idx_allocations_item ON bill_item_allocations (bill_item_id)',
      'CREATE INDEX idx_payments_ref ON payments (ref_type, ref_id)',
      'CREATE INDEX idx_payments_party ON payments (party_id)',
      'CREATE INDEX idx_stock_moves_product ON stock_moves (product_id, moved_at)',
      'CREATE INDEX idx_stock_moves_ref ON stock_moves (ref_type, ref_id)',
      'CREATE INDEX idx_purchases_supplier ON purchases (supplier_id, purchase_date)',
      'CREATE INDEX idx_purchase_items_purchase ON purchase_items (purchase_id)',
      'CREATE INDEX idx_expenses_date ON expenses (spent_at)',
      // v3 indexes
      'CREATE INDEX IF NOT EXISTS idx_business_device ON business (device_id, sync_status)',
      'CREATE INDEX IF NOT EXISTS idx_app_user_uid ON app_user (uid)',
      'CREATE INDEX IF NOT EXISTS idx_variant_product ON variant (product_id, active)',
      'CREATE INDEX IF NOT EXISTS idx_batch_purchase ON stock_batch (purchase_id)',
      'CREATE INDEX IF NOT EXISTS idx_batch_variant ON stock_batch (variant_id)',
      'CREATE INDEX IF NOT EXISTS idx_sync_queue_status ON sync_queue (sync_status, attempt_count)',
      'CREATE INDEX IF NOT EXISTS idx_sync_state_collection ON sync_state (collection)',
    ];
    for (final s in stmts) {
      await customStatement(s);
    }
  }
}
