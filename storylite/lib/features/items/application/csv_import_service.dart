import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/vault_service.dart';
import '../../inventory/application/stock_service.dart';
import 'csv_import_parser.dart';
import 'item_service.dart';

/// Whether a planned import row creates a new item or updates an existing one.
enum CsvImportAction { create, update }

/// One planned row: the validated CSV row plus how it will be applied
/// (create vs update) against the current item list.
class CsvImportPlanRow {
  final CsvImportItem row;
  final CsvImportAction action;
  final String? existingItemId;

  const CsvImportPlanRow({
    required this.row,
    required this.action,
    this.existingItemId,
  });
}

class CsvImportSummary {
  final int created;
  final int updated;

  const CsvImportSummary({required this.created, required this.updated});

  int get total => created + updated;
}

/// Applies a parsed CSV import to the database.
///
/// [buildPlan] classifies rows against the current items so the UI can show a
/// preview ("X new, Y updated") before anything is written. [commit] then runs
/// the whole import as one all-or-nothing transaction — any failure rolls back
/// the entire batch, so a partially-committed import is impossible.
class CsvImportService {
  final AppDatabase _db;
  final ItemService _itemService;
  final OutboxService _outbox;
  final VaultService? _vaultService;

  CsvImportService(AppDatabase db,
      {ItemService? itemService,
      OutboxService? outboxService,
      VaultService? vaultService})
      : _db = db,
        _itemService = itemService ?? ItemService(db),
        _outbox = outboxService ?? OutboxService(db),
        _vaultService = vaultService;

  /// Classifies each row as create or update by normalized name match.
  Future<List<CsvImportPlanRow>> buildPlan(List<CsvImportItem> rows) async {
    final existing = await _itemService.getItems(showAll: true);
    final byName = {for (final i in existing) normalizeImportName(i.name): i};

    return [
      for (final row in rows)
        CsvImportPlanRow(
          row: row,
          action: byName.containsKey(normalizeImportName(row.name))
              ? CsvImportAction.update
              : CsvImportAction.create,
          existingItemId: byName[normalizeImportName(row.name)]?.id,
        ),
    ];
  }

  /// Applies the plan atomically. Matches are re-resolved against the database
  /// inside the transaction rather than trusting a possibly-stale plan, and
  /// rows that target the same normalized name later in the file apply on top
  /// of whatever earlier rows created.
  Future<CsvImportSummary> commit(
    List<CsvImportPlanRow> plan, {
    required String createdBy,
  }) async {
    var created = 0;
    var updated = 0;

    // Auto snapshot before the risky operation (ADR-0014). The snapshot is
    // insurance, not a gate: never block the import on capturing it.
    final vaultService = _vaultService;
    if (vaultService != null) {
      try {
        await vaultService.capture(
          note: 'Auto Snapshot — Before Item Import',
          kind: vaultAutoKind,
        );
      } catch (_) {}
    }

    await _db.transaction(() async {
      final items = await _itemService.getItems(showAll: true);
      final itemByName = {for (final i in items) normalizeImportName(i.name): i};

      final categories = await _itemService.getCategories();
      final units = await _itemService.getUnits();
      final categoryByName = {
        for (final c in categories) normalizeImportName(c.name): c.id,
      };
      final unitByName = {
        for (final u in units) normalizeImportName(u.name): u.id,
      };

      final stockService = StockService(_db, _outbox);

      for (final planRow in plan) {
        final row = planRow.row;
        final normalizedName = normalizeImportName(row.name);
        final existing = itemByName[normalizedName];

        final categoryId =
            row.category != null
                ? await _resolveCategory(
                    row.category!, categoryByName, createdBy)
                : null;
        final unitId = await _resolveUnit(row.unit, unitByName, createdBy);

        if (existing == null) {
          final createdItem = await _itemService.createItem(
            name: row.name,
            description: row.description,
            categoryId: categoryId,
            unitId: unitId,
            costPrice: row.costPrice,
            sellingPrice: row.sellingPrice,
            allowPriceOverride: row.allowPriceOverride,
            lowStockThreshold: row.lowStockThreshold,
            hasExpiryDate: row.trackExpiry,
            initialStock: row.initialStock,
            createdBy: createdBy,
          );
          itemByName[normalizeImportName(createdItem.name)] = createdItem;
          created++;
        } else {
          await _itemService.updateItem(
            id: existing.id,
            name: row.name,
            description: row.description,
            categoryId: categoryId,
            unitId: unitId,
            costPrice: row.costPrice,
            sellingPrice: row.sellingPrice,
            allowPriceOverride: row.allowPriceOverride,
            lowStockThreshold: row.lowStockThreshold,
            hasExpiryDate: row.trackExpiry,
            createdBy: createdBy,
          );
          updated++;

          if (row.initialStock > 0) {
            await stockService.adjustStock(
              createdBy: createdBy,
              itemId: existing.id,
              quantityChange: row.initialStock,
              reason: 'Imported initial stock',
              unitCost: row.costPrice,
            );
          }
        }
      }
    });

    return CsvImportSummary(created: created, updated: updated);
  }

  Future<String?> _resolveCategory(
    String name,
    Map<String, String> cache,
    String createdBy,
  ) async {
    final normalized = normalizeImportName(name);
    final existing = cache[normalized];
    if (existing != null) return existing;

    final created = await _itemService.createCategory(name, createdBy: createdBy);
    cache[normalized] = created.id;
    return created.id;
  }

  Future<String> _resolveUnit(
    String name,
    Map<String, String> cache,
    String createdBy,
  ) async {
    final normalized = normalizeImportName(name);
    final existing = cache[normalized];
    if (existing != null) return existing;

    final created = await _itemService.createUnit(
      name: name,
      symbol: name,
      allowsDecimals: true,
      createdBy: createdBy,
    );
    cache[normalized] = created.id;
    return created.id;
  }
}