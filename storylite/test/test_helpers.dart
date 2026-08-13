import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';

const seedUuid = Uuid();

/// Seeds a fresh, fully-open stock batch for a product.
Future<String> seedBatch(
  AppDatabase db, {
  required String productId,
  required double quantity,
  required int unitCost,
  DateTime? receivedAt,
  DateTime? expiryDate,
  String? sourceTransactionId,
}) async {
  final id = seedUuid.v7();
  await db.into(db.stockBatch).insert(StockBatchCompanion.insert(
        id: id,
        productId: productId,
        originalQuantity: quantity,
        remainingQuantity: quantity,
        unitCost: unitCost,
        receivedAt: Value(receivedAt ?? DateTime(2025, 1, 1)),
        sourceTransactionId: sourceTransactionId ?? 'seed',
        expiryDate: Value(expiryDate),
      ));
  return id;
}
