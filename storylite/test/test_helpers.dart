import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/catch_otp_service.dart';

const seedUuid = Uuid();

/// Seeds a fresh, fully-open stock batch for an item.
Future<String> seedBatch(
  AppDatabase db, {
  required String itemId,
  required double quantity,
  required int unitCost,
  DateTime? receivedAt,
  DateTime? expiryDate,
  String? sourceTransactionId,
}) async {
  final id = seedUuid.v7();
  await db.into(db.stockBatch).insert(StockBatchCompanion.insert(
        id: id,
        itemId: itemId,
        originalQuantity: quantity,
        remainingQuantity: quantity,
        unitCost: unitCost,
        receivedAt: Value(receivedAt ?? DateTime(2025, 1, 1)),
        sourceTransactionId: sourceTransactionId ?? 'seed',
        expiryDate: Value(expiryDate),
      ));
  return id;
}

/// A scriptable fake for the catch OTP gateway — no real network in tests.
class FakeOtpClient implements CatchOtpClient {
  /// When set, `sendOtp` fails with this message.
  String? sendFailure;

  /// When > 0, `sendOtp` reports the cooldown active with this wait.
  int cooldownSeconds = 0;

  /// Scriptable `verifyOtp` result; defaults to success.
  OtpVerifyResult Function()? onVerify;

  int sendCount = 0;
  int verifyCount = 0;
  String? lastIdentity;
  CatchAccount? lastAccount;

  @override
  Future<OtpSendResult> sendOtp({required String identity}) async {
    sendCount++;
    lastIdentity = identity;
    if (sendFailure != null) return OtpSendFailure(sendFailure!);
    if (cooldownSeconds > 0) return OtpCooldownActive(cooldownSeconds);
    return const OtpSendSuccess();
  }

  @override
  Future<OtpVerifyResult> verifyOtp({
    required String identity,
    required String otp,
    CatchAccount? account,
  }) async {
    verifyCount++;
    lastIdentity = identity;
    lastAccount = account;
    if (onVerify != null) return onVerify!();
    return const OtpVerifySuccess();
  }
}