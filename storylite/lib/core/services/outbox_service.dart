import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../database/database.dart';

const _uuid = Uuid();

class OutboxService {
  final AppDatabase _db;

  OutboxService(this._db);

  OutboxEventCompanion createEvent({
    required String eventType,
    required String aggregateType,
    required String aggregateId,
    required Map<String, dynamic> payload,
    String? actorId,
    String? actorName,
    int? deviceId,
    Map<String, dynamic>? detail,
  }) {
    final enriched = <String, dynamic>{
      ...payload,
      if (actorId != null) 'actorId': actorId,
      if (actorName != null) 'actorName': actorName,
      if (deviceId != null) 'deviceId': deviceId,
      if (detail != null) 'detail': detail,
    };
    return OutboxEventCompanion.insert(
      id: _uuid.v7(),
      eventType: eventType,
      aggregateType: aggregateType,
      aggregateId: aggregateId,
      payload: jsonEncode(enriched),
    );
  }
}
