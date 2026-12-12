import 'package:drift/drift.dart';

/// Shared sync bookkeeping. Money is always integer paise; quantities are
/// integer thousandths (2.5 m = 2500); times are UTC epoch milliseconds.
/// Every table carries: id (UUID made on device), created_at, updated_at,
/// deleted_at, device_id, sync_status.
mixin SyncColumns on Table {
  /// Device that created/last edited this row (UUID made on device).
  TextColumn get deviceId => text()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  TextColumn get updatedBy => text().withDefault(const Constant('local'))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  IntColumn get deletedAt => integer().nullable()();

  /// pending | synced
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
}

@DataClassName('PrefRow')
class AppPrefs extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('ProductRow')
class Products extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get code => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('Cloth'))();
  TextColumn get colorName => text().withDefault(const Constant(''))();

  /// m | pcs
  TextColumn get unit => text().withDefault(const Constant('m'))();
  IntColumn get purchasePaise => integer().withDefault(const Constant(0))();
  IntColumn get salePaise => integer().withDefault(const Constant(0))();
  IntColumn get lowStockMilli => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PartyRow')
class Parties extends Table with SyncColumns {
  TextColumn get id => text()();

  /// customer | supplier
  TextColumn get kind => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BillRow')
class Bills extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get billNo => text().withLength(min: 1, max: 40)();

  /// sale | return
  TextColumn get kind => text()();
  TextColumn get originalBillId => text().nullable()();
  TextColumn get partyId => text().nullable().references(Parties, #id)();
  IntColumn get billDate => integer()();
  IntColumn get subtotalPaise => integer()();
  IntColumn get discountPaise => integer().withDefault(const Constant(0))();
  IntColumn get totalPaise => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BillItemRow')
class BillItems extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get billId => text().references(Bills, #id)();
  TextColumn get productId => text().nullable().references(Products, #id)();

  /// On a return line, points at the sale line being returned.
  TextColumn get sourceBillItemId => text().nullable()();
  TextColumn get nameSnapshot => text()();
  TextColumn get unit => text().withDefault(const Constant('m'))();
  IntColumn get qtyMilli => integer()();
  IntColumn get unitPricePaise => integer()();
  IntColumn get costPaise => integer().withDefault(const Constant(0))();

  /// Exact cost of the whole line, so FIFO costs never lose paise to
  /// rounding. For return lines this is the cost put back into stock (good
  /// returns only).
  IntColumn get costTotalPaise => integer().withDefault(const Constant(0))();
  IntColumn get linePaise => integer()();

  /// good | damaged. Only meaningful on return lines.
  TextColumn get condition => text().withDefault(const Constant('good'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One FIFO slice taken from a batch when a sale is paid. Returns walk these
/// slices backwards so the exact batch cost goes back to stock.
@DataClassName('BillItemAllocationRow')
class BillItemAllocations extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get billItemId => text().references(BillItems, #id)();
  TextColumn get productId => text().references(Products, #id)();
  IntColumn get qtyMilli => integer()();
  IntColumn get unitCostPaise => integer()();
  IntColumn get returnedMilli => integer().withDefault(const Constant(0))();
  IntColumn get damagedMilli => integer().withDefault(const Constant(0))();
  IntColumn get seq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PaymentRow')
class Payments extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get partyId => text().nullable().references(Parties, #id)();

  /// bill | purchase | null
  TextColumn get refType => text().nullable()();
  TextColumn get refId => text().nullable()();

  /// in | out (shop receives / shop pays)
  TextColumn get direction => text()();
  IntColumn get amountPaise => integer()();

  /// cash | upi | card | credit
  TextColumn get mode => text().withDefault(const Constant('cash'))();
  IntColumn get paidAt => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StockMoveRow')
class StockMoves extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();

  /// purchase | sale | return | adjust | opening
  TextColumn get kind => text()();

  /// Signed thousandths. Purchase/opening/return positive, sale negative.
  IntColumn get qtyMilli => integer()();

  /// Unit cost at the time of the movement.
  IntColumn get costPaise => integer().withDefault(const Constant(0))();
  TextColumn get refType => text().nullable()();
  TextColumn get refId => text().nullable()();
  IntColumn get movedAt => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PurchaseRow')
class Purchases extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get purchaseNo => text().withLength(min: 1, max: 40)();
  TextColumn get supplierId => text().nullable().references(Parties, #id)();
  IntColumn get purchaseDate => integer()();
  IntColumn get totalPaise => integer()();

  /// Transport, loading, commission. Spread into the stock cost, never an
  /// expense.
  IntColumn get extraPaise => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PurchaseItemRow')
class PurchaseItems extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get purchaseId => text().references(Purchases, #id)();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get nameSnapshot => text()();
  TextColumn get unit => text().withDefault(const Constant('m'))();
  IntColumn get qtyMilli => integer()();
  IntColumn get costPaise => integer()();
  IntColumn get linePaise => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExpenseRow')
class Expenses extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get category => text().withDefault(const Constant('Other'))();
  IntColumn get amountPaise => integer()();
  IntColumn get spentAt => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SyncMetaRow')
class SyncMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

/// One shop. Holds the shop name and settings shared across devices.
@DataClassName('BusinessRow')
class Business extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// App user (owner or helper) with permissions.
@DataClassName('AppUserRow')
class AppUser extends Table with SyncColumns {
  TextColumn get id => text()();

  /// Firebase auth uid.
  TextColumn get uid => text()();

  /// owner | helper
  TextColumn get role => text().withDefault(const Constant('helper'))();

  /// Comma-separated permission keys, e.g. 'can_sell_below_cost,can_see_profit'.
  TextColumn get permissions => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Product — the cloth item (no price here; price lives on variant/batch).
@DataClassName('ProductRow2')
class Product2 extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get code => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('Cloth'))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Size/colour variant of a product. Default price is only a suggestion.
@DataClassName('VariantRow')
class Variant extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Product2, #id)();

  /// S, M, L, XL, XXL, Free
  TextColumn get size => text().withLength(min: 1, max: 10)();

  /// Colour name, e.g. "Navy", "Red"
  TextColumn get colour => text().withDefault(const Constant(''))();

  /// Default selling price in paise (suggestion only; actual price is per sale line).
  IntColumn get defaultPricePaise => integer().withDefault(const Constant(0))();

  /// Local photo path only — never uploaded to Firebase.
  TextColumn get photoPath => text().nullable()();

  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One batch from a purchase. Landed cost includes extra cost spread over pieces.
/// Dart class named StockBatch to avoid clash with drift's Batch runtime API.
@DataClassName('BatchRow')
class StockBatch extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get purchaseId => text().nullable().references(Purchases, #id)();

  TextColumn get variantId => text().references(Variant, #id)();

  /// Quantity bought (thousandths).
  IntColumn get qtyIn => integer()();

  /// Landed unit cost in paise = (unit_cost * qty + extra_cost) / qty.
  IntColumn get unitCostPaise => integer()();

  /// Quantity still available (derived from qty_in minus allocations).
  IntColumn get qtyRemaining => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Outbox entry — one per entity change, sent in batched writes when online.
/// idempotencyKey = entity id, so retrying never duplicates.
@DataClassName('SyncQueueRow')
class SyncQueue extends Table with SyncColumns {
  TextColumn get id => text()();

  /// sale | return | purchase | adjustment | expense | product | variant | customer | supplier | user
  TextColumn get entityType => text()();

  /// Idempotency key — the entity id on the originating device.
  TextColumn get entityId => text()();

  /// insert | update | delete
  TextColumn get operation => text()();

  /// JSON payload of the full entity (items, allocations, payments etc.).
  TextColumn get payload => text()();

  IntColumn get attemptCount => integer().withDefault(const Constant(0))();

  IntColumn get lastAttemptAt => integer().nullable()();

  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cursor per collection for incremental pull. Never re-read everything.
@DataClassName('SyncStateRow')
class SyncState extends Table {
  TextColumn get id => text()();

  /// sales | returns | purchases | adjustments | expenses | products | variants | customers | suppliers
  TextColumn get collection => text()();

  /// Last server_ts applied for this collection on this device.
  IntColumn get cursor => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {collection};
}
