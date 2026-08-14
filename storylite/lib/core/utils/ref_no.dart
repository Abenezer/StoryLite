import 'package:drift/drift.dart';
import '../database/database.dart';

String refNoPrefix(String entityType) {
  switch (entityType) {
    case 'sale':
      return 'SALE';
    case 'receiving':
      return 'REC';
    case 'stock_adjustment':
      return 'ADJ';
    case 'cash_transaction':
      return 'CASH';
    case 'cash_count':
      return 'COUNT';
    case 'stock_count':
      return 'SCOUNT';
    default:
      return 'UNK';
  }
}

Future<String> generateRefNo(
  AppDatabase db,
  int deviceId,
  String entityType,
) async {
  final prefix = refNoPrefix(entityType);
  final existing = await (db.select(db.deviceSequence)
    ..where((ds) => ds.deviceId.equals(deviceId) & ds.entityType.equals(entityType)))
      .getSingleOrNull();

  int nextSeq;
  if (existing != null) {
    nextSeq = existing.lastSequence + 1;
    await (db.update(db.deviceSequence)
      ..where((ds) => ds.deviceId.equals(deviceId) & ds.entityType.equals(entityType)))
        .write(DeviceSequenceCompanion(lastSequence: Value(nextSeq)));
  } else {
    nextSeq = 1;
    await db.into(db.deviceSequence).insert(DeviceSequenceCompanion.insert(
      deviceId: deviceId,
      entityType: entityType,
      lastSequence: 1,
    ));
  }

  return '$prefix-$deviceId-$nextSeq';
}
