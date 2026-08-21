import 'package:material_ui/material_ui.dart';
import 'app/app.dart';
import 'core/database/database.dart';
import 'core/database/seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  await seedDatabase(database);

  runApp(StoryLiteApp(database: database));
}
