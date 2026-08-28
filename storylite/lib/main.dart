import 'package:material_ui/material_ui.dart';
import 'app/app.dart';
import 'core/database/database.dart';
import 'core/database/seed.dart';
import 'core/services/vault_service.dart';
import 'core/utils/app_info.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();

  // Auto snapshot before a schema-changing upgrade (ADR-0014). With Shorebird
  // OTA there is no pre-upgrade hook, so startup-before-migration is the
  // protection. Never blocks startup on vault failure (e.g. web, where there
  // is no vault).
  try {
    await VaultService.snapshotBeforeUpdate(
      currentSchemaVersion: database.schemaVersion,
      appVersion: AppInfo.version,
    );
  } catch (_) {}

  await seedDatabase(database);

  runApp(StoryLiteApp(database: database));
}
