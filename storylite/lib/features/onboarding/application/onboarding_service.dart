import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/actor_resolver.dart';
import '../../../core/services/auth_service.dart';

const _uuid = Uuid();

class OnboardingService {
  final AppDatabase _db;
  final AuthService _authService;

  OnboardingService(this._db, this._authService);

  Future<void> completeOnboarding({
    required String storeName,
    required String ownerName,
    required String pin,
    required int deviceId,
    String? storeType,
    String? ownerPhone,
  }) async {
    await _db.transaction(() async {
      await _db.into(_db.store).insert(StoreCompanion.insert(
        id: _uuid.v7(),
        name: storeName,
        storeType: Value(storeType),
      ));

      await _db.into(_db.settings).insert(SettingsCompanion.insert(
        key: 'deviceId',
        value: deviceId.toString(),
      ));

      await _authService.createUser(
        name: ownerName,
        pin: pin,
        role: 'owner',
        phone: ownerPhone,
      );

      await _db.into(_db.settings).insert(SettingsCompanion.insert(
        key: 'onboardingComplete',
        value: 'true',
      ));
    });
  }

  Future<bool> isOnboardingComplete() async {
    final setting = await (_db.select(_db.settings)
      ..where((s) => s.key.equals('onboardingComplete')))
        .getSingleOrNull();
    return setting?.value == 'true';
  }

  Future<int> getDeviceId() => ActorResolver(_db).deviceId();
}
