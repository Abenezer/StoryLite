import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';

const _uuid = Uuid();

Future<void> seedDatabase(AppDatabase db) async {
  final existingUnits = await db.select(db.unit).get();
  if (existingUnits.isNotEmpty) return;

  final presetUnits = [
    ('Piece', 'pc', false),
    ('Kilogram', 'kg', true),
    ('Gram', 'g', true),
    ('Liter', 'L', true),
    ('Milliliter', 'mL', true),
    ('Meter', 'm', true),
    ('Centimeter', 'cm', true),
  ];

  for (final unit in presetUnits) {
    await db.into(db.unit).insert(UnitCompanion.insert(
      id: _uuid.v7(),
      name: unit.$1,
      symbol: unit.$2,
      allowsDecimals: Value(unit.$3),
      isPreset: const Value(true),
    ));
  }
}
