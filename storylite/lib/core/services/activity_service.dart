import 'dart:convert';
import 'package:drift/drift.dart';
import '../database/database.dart';

/// Read model for one outbox entry as shown on the owner activity screen.
class ActivityItem {
  final String eventType;
  final String aggregateType;
  final String aggregateId;
  final DateTime createdAt;
  final String? actorName;
  final int? deviceId;
  final String? refNo;
  final Map<String, dynamic>? detail;

  ActivityItem({
    required this.eventType,
    required this.aggregateType,
    required this.aggregateId,
    required this.createdAt,
    this.actorName,
    this.deviceId,
    this.refNo,
    this.detail,
  });
}

/// Read-only view over the outbox-as-audit-log (ADR-0006, amended).
///
/// Returns items in chronological order regardless of `status`; the owner
/// activity screen renders them newest-first. Actor names come from the
/// payload snapshot so they resolve even after the user is deleted.
class ActivityService {
  final AppDatabase _db;

  ActivityService(this._db);

  Future<List<ActivityItem>> getActivity({String? eventType}) async {
    var query = _db.select(_db.outboxEvent);
    if (eventType != null && eventType.isNotEmpty) {
      query = query..where((e) => e.eventType.equals(eventType));
    }
    query = query..orderBy([
      (e) => OrderingTerm(expression: e.createdAt, mode: OrderingMode.asc),
    ]);

    final rows = await query.get();
    return rows.map(_toItem).toList();
  }

  ActivityItem _toItem(OutboxEventData event) {
    Map<String, dynamic> payload = const {};
    try {
      payload = jsonDecode(event.payload) as Map<String, dynamic>;
    } catch (_) {
      // A malformed payload still renders with null enrichment fields.
    }
    return ActivityItem(
      eventType: event.eventType,
      aggregateType: event.aggregateType,
      aggregateId: event.aggregateId,
      createdAt: event.createdAt,
      actorName: payload['actorName'] as String?,
      deviceId: payload['deviceId'] as int?,
      refNo: payload['refNo'] as String?,
      detail: payload['detail'] as Map<String, dynamic>?,
    );
  }

  /// Resolves the creator name for a document record from its `*_created`
  /// event payload snapshot.
  ///
  /// Sale, receiving and adjustment rows carry only `createdBy` (no name
  /// column), so the display name comes from the audit-log snapshot and still
  /// resolves after the creating user is deleted.
  Future<String?> creatorNameFor({
    required String aggregateType,
    required String aggregateId,
  }) async {
    final events = await (_db.select(_db.outboxEvent)
          ..where((e) => e.aggregateType.equals(aggregateType) &
              e.aggregateId.equals(aggregateId))
          ..orderBy([(e) => OrderingTerm(expression: e.createdAt)]))
        .get();
    for (final event in events) {
      if (!event.eventType.endsWith('_created')) continue;
      try {
        final payload = jsonDecode(event.payload) as Map<String, dynamic>;
        final name = payload['actorName'] as String?;
        if (name != null && name.isNotEmpty) return name;
      } catch (_) {
        // Malformed payload; keep looking.
      }
    }
    return null;
  }
}
