import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';
import '../utils/ref_no.dart';
import 'actor_resolver.dart';
import 'cash_service.dart';
import 'outbox_service.dart';

const _uuid = Uuid();

/// Snaps the drawer (ADR-0011): computes the expected cash from the ledger
/// over `[previous count date → this count date)` — the first count bounds
/// from the store's start — then stores an immutable expected/actual/
/// difference snapshot. A count never writes a `CashTransaction` row: the
/// drawer is only ever changed by deliberately booked movements.
class CashCountService {
  final AppDatabase _db;
  final OutboxService _outbox;
  final ActorResolver _actors;
  final CashService _cash;

  CashCountService(this._db)
      : _outbox = OutboxService(_db),
        _actors = ActorResolver(_db),
        _cash = CashService(_db);

  Future<CashCountData> createCashCount({
    required int actualCash,
    required String countedBy,
    DateTime? countDate,
    String? note,
  }) async {
    final date = countDate ?? DateTime.now();

    return _db.transaction(() async {
      final previous = await getLastCount();
      final expected = await _cash.ledgerNet(from: previous?.countDate, to: date);
      final difference = actualCash - expected;

      final deviceId = await _actors.deviceId();
      final refNo = await generateRefNo(_db, deviceId, 'cash_count');
      final id = _uuid.v7();

      await _db.into(_db.cashCount).insert(CashCountCompanion.insert(
            id: id,
            refNo: refNo,
            countDate: Value(date),
            expectedCash: expected,
            actualCash: actualCash,
            difference: difference,
            note: Value(note),
            countedBy: countedBy,
          ));

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
            eventType: 'cash_count_created',
            aggregateType: 'cash_count',
            aggregateId: id,
            payload: {'refNo': refNo},
            actorId: countedBy.isEmpty ? null : countedBy,
            actorName: await _actors.actorName(countedBy),
            deviceId: deviceId,
            detail: {
              'expectedCash': expected,
              'actualCash': actualCash,
              'difference': difference,
            },
          ));

      return (_db.select(_db.cashCount)..where((c) => c.id.equals(id)))
          .getSingle();
    });
  }

  /// All counts, newest first.
  Future<List<CashCountData>> getCounts() {
    return (_db.select(_db.cashCount)
          ..orderBy([
            (c) => OrderingTerm(expression: c.countDate, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<CashCountData?> getLastCount() async {
    final rows = await (_db.select(_db.cashCount)
          ..orderBy([
            (c) => OrderingTerm(expression: c.countDate, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first;
  }
}
