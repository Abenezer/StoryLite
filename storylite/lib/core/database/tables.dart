import 'package:drift/drift.dart';

class Store extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get storeType => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class User extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get pinHash => text()();
  TextColumn get salt => text()();
  TextColumn get role => text()(); // owner | operator
  TextColumn get phone => text().nullable()(); // owner's verified phone (E.164)
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ItemCategory extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get createdBy => text().nullable()();
  TextColumn get createdByName => text().nullable()();
}

class Unit extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get symbol => text()();
  BoolColumn get allowsDecimals => boolean().withDefault(const Constant(false))();
  BoolColumn get isPreset => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get createdBy => text().nullable()();
  TextColumn get createdByName => text().nullable()();
}

class Item extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get unitId => text()();
  IntColumn get costPrice => integer()();
  IntColumn get sellingPrice => integer()();
  BoolColumn get allowPriceOverride => boolean().withDefault(const Constant(false))();
  IntColumn get lowStockThreshold => integer().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get hasExpiryDate => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get createdBy => text().nullable()();
  TextColumn get createdByName => text().nullable()();
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class DeviceSequence extends Table {
  IntColumn get deviceId => integer()();
  TextColumn get entityType => text()();
  IntColumn get lastSequence => integer()();

  @override
  Set<Column> get primaryKey => {deviceId, entityType};
}

class Sale extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get createdBy => text()();
  IntColumn get totalAmount => integer()();
  TextColumn get saleStatus => text().withDefault(const Constant('active'))(); // active | voided
  DateTimeColumn get voidedAt => dateTime().nullable()();
  TextColumn get customerId => text().nullable()();
  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))(); // cash | credit
}

class Supplier extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get createdBy => text().nullable()();
  TextColumn get createdByName => text().nullable()();
}

class Customer extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get createdBy => text().nullable()();
  TextColumn get createdByName => text().nullable()();
}

class SaleItem extends Table {
  TextColumn get id => text()();
  TextColumn get saleId => text()();
  TextColumn get itemId => text()();
  TextColumn get itemName => text()();
  RealColumn get quantity => real()();
  IntColumn get unitPrice => integer()();
  IntColumn get costPrice => integer()();
  IntColumn get subtotal => integer()();
  IntColumn get cogs => integer().withDefault(const Constant(0))();
  TextColumn get unitId => text()();
  TextColumn get unitName => text()();
  TextColumn get unitSymbol => text()();
}

class Receiving extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get receivingDate => dateTime().nullable()();
  TextColumn get createdBy => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get supplierId => text().nullable()();
}

class ReceivingItem extends Table {
  TextColumn get id => text()();
  TextColumn get receivingId => text()();
  TextColumn get itemId => text()();
  TextColumn get itemName => text()();
  RealColumn get quantity => real()();
  IntColumn get costPrice => integer()();
  TextColumn get unitId => text()();
  TextColumn get unitName => text()();
  TextColumn get unitSymbol => text()();
}

class StockBatch extends Table {
  TextColumn get id => text()();
  TextColumn get itemId => text()();
  RealColumn get originalQuantity => real()();
  RealColumn get remainingQuantity => real()();
  IntColumn get unitCost => integer()();
  DateTimeColumn get receivedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  TextColumn get sourceTransactionId => text()();
  TextColumn get receivingItemId => text().nullable()();
}

/// Ledger rows recording which batches a sale item consumed. Append-only: rows
/// survive sale void (ADR-0005), where they drive exact per-batch restore.
class SaleItemBatch extends Table {
  TextColumn get saleItemId => text()();
  TextColumn get batchId => text()();
  RealColumn get consumedQuantity => real()();
  IntColumn get unitCost => integer()();
  IntColumn get consumedCost => integer()();

  @override
  Set<Column> get primaryKey => {saleItemId, batchId};
}

class StockMovement extends Table {
  TextColumn get id => text()();
  TextColumn get itemId => text()();
  RealColumn get quantityChange => real()();
  TextColumn get type => text()(); // receiving | sale | sale_void | adjustment
  TextColumn get referenceType => text()(); // sale | receiving | adjustment
  TextColumn get referenceId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class StockAdjustment extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  TextColumn get itemId => text()();
  RealColumn get previousQuantity => real()();
  RealColumn get newQuantity => real()();
  RealColumn get quantityChange => real()();
  TextColumn get reason => text()();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class OutboxEvent extends Table {
  TextColumn get id => text()();
  TextColumn get eventType => text()();
  TextColumn get aggregateType => text()();
  TextColumn get aggregateId => text()();
  TextColumn get payload => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending | processed
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// The single cash authority (ADR-0011): one row per cash movement, append-only.
/// `direction` carries the sign (`in` | `out`); `amount` is always positive.
/// `type = refund` with `saleId` set is a sale-void reversal; with `saleId`
/// null it is a manual refund to a customer.
class CashTransaction extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  TextColumn get direction => text()(); // in | out
  TextColumn get type => text()(); // sale | customer_payment | expense | owner_withdrawal | owner_deposit | refund | other
  IntColumn get amount => integer()(); // minor units, always positive
  TextColumn get saleId => text().nullable()();
  TextColumn get customerId => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// An immutable drawer snapshot (ADR-0011): expected/actual/difference are
/// frozen at count time. A count never writes a CashTransaction row.
class CashCount extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  DateTimeColumn get countDate => dateTime().withDefault(currentDateAndTime)();
  IntColumn get expectedCash => integer()();
  IntColumn get actualCash => integer()();
  IntColumn get difference => integer()();
  TextColumn get note => text().nullable()();
  TextColumn get countedBy => text()();
  DateTimeColumn get countedAt => dateTime().withDefault(currentDateAndTime)();
}

/// A stock-count session header. `appliedAt` guards against double-applying a
/// reconciliation; the adjustments themselves live in the existing
/// StockAdjustment rows created when the count is applied.
class StockCount extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  DateTimeColumn get countDate => dateTime().withDefault(currentDateAndTime)();
  TextColumn get countedBy => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get appliedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// One counted item on a stock count. `systemQtySnapshot` is captured at
/// count time but hidden during the blind-count step; `difference` is the
/// signed adjustment needed to make on hand match the physical count.
class StockCountItem extends Table {
  TextColumn get id => text()();
  TextColumn get stockCountId => text()();
  TextColumn get itemId => text()();
  RealColumn get systemQtySnapshot => real()();
  RealColumn get countedQty => real()();
  RealColumn get difference => real()();
}

/// The snapshot stamp written immediately before a Data Vault capture, so
/// each snapshot file is self-describing (ADR-0014). Single row (`id = 1`).
/// In the live database the row is provenance of the last capture or restore —
/// never read for business logic. The SQL table is named `app_info` so the
/// Dart class stays free for the utils metadata holder.
class SnapshotStamp extends Table {
  IntColumn get id => integer()();
  TextColumn get storeName => text().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get appVersion => text().nullable()();
  IntColumn get schemaVersion => integer().nullable()();
  TextColumn get kind => text().nullable()(); // manual | auto
  DateTimeColumn get capturedAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'app_info';
}
