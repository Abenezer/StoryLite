import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';
import '../utils/ref_no.dart';
import 'actor_resolver.dart';
import 'outbox_service.dart';

const _uuid = Uuid();

/// The single writer of `CashTransaction` rows and the drawer-balance/ledger
/// query authority (ADR-0011). Widgets never write a cash row directly: sale
/// receipts and sale-void reversals flow through here (called from inside the
/// sale transaction), and the book-transaction screen calls it for every other
/// movement (expense, withdrawal, deposit, manual refund, customer payment).
class CashService {
  final AppDatabase _db;
  final OutboxService _outbox;
  final ActorResolver _actors;

  CashService(this._db)
      : _outbox = OutboxService(_db),
        _actors = ActorResolver(_db);

  /// Books one cash movement as an append-only ledger row (ADR-0011).
  ///
  /// [direction] is `in` or `out`; [amount] is always positive minor units —
  /// the direction carries the sign. Every booking writes a
  /// `cash_transaction_booked` outbox event in the same transaction.
  ///
  /// [type] is one of `sale`, `customer_payment`, `expense`,
  /// `owner_withdrawal`, `owner_deposit`, `refund`, `other`. A `refund` with
  /// [saleId] set is a sale-void reversal; with [saleId] null it is a manual
  /// refund to a customer and requires [customerId].
  Future<CashTransactionData> bookCashTransaction({
    required String direction,
    required String type,
    required int amount,
    String? saleId,
    String? customerId,
    String? note,
    required String createdBy,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    if (direction != 'in' && direction != 'out') {
      throw ArgumentError.value(direction, 'direction', 'must be "in" or "out"');
    }
    if ((type == 'customer_payment' ||
            (type == 'refund' && saleId == null)) &&
        (customerId == null || customerId.isEmpty)) {
      throw ArgumentError.value(customerId, 'customerId',
          'required for $type');
    }

    return _db.transaction(() async {
      final deviceId = await _actors.deviceId();
      final refNo = await generateRefNo(_db, deviceId, 'cash_transaction');
      final id = _uuid.v7();

      await _db.into(_db.cashTransaction).insert(CashTransactionCompanion.insert(
            id: id,
            refNo: refNo,
            direction: direction,
            type: type,
            amount: amount,
            saleId: Value(saleId),
            customerId: Value(customerId),
            note: Value(note),
            createdBy: createdBy,
          ));

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
            eventType: 'cash_transaction_booked',
            aggregateType: 'cash_transaction',
            aggregateId: id,
            payload: {'refNo': refNo},
            actorId: createdBy.isEmpty ? null : createdBy,
            actorName: await _actors.actorName(createdBy),
            deviceId: deviceId,
            detail: {
              'direction': direction,
              'type': type,
              'amount': amount,
            },
          ));

      return (_db.select(_db.cashTransaction)..where((t) => t.id.equals(id)))
          .getSingle();
    });
  }

  /// All ledger rows, newest first.
  Future<List<CashTransactionData>> getLedger() {
    return (_db.select(_db.cashTransaction)
          ..orderBy([
            (t) => OrderingTerm(
                expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// Derived drawer balance: `Σ in − Σ out` across the whole ledger.
  Future<int> getDrawerBalance() => ledgerNet();

  /// Net ledger flow in the `[from, to)` window, `in` as positive and `out` as
  /// negative. With no bounds it covers the whole ledger. This is the expected
  /// cash authority: void reversals self-cancel, so nothing is special-cased.
  Future<int> ledgerNet({DateTime? from, DateTime? to}) async {
    var query = _db.select(_db.cashTransaction);
    if (from != null) {
      query = query..where((t) => t.createdAt.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query = query..where((t) => t.createdAt.isSmallerThanValue(to));
    }
    final rows = await query.get();
    return rows.fold<int>(
        0, (sum, r) => sum + (r.direction == 'in' ? r.amount : -r.amount));
  }
}
