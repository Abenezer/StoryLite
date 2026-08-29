import 'package:csv/csv.dart';

import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';

/// Normalizes a free-text name for equality matching: lowercase, all
/// whitespace stripped. "Coca Cola" and "CocaCola" are the same item.
String normalizeImportName(String value) =>
    value.toLowerCase().replaceAll(RegExp(r'\s'), '');

/// The header row of the downloadable item template and the columns expected
/// when parsing an imported file. Kept in sync with [CsvImportParser].
const csvTemplateHeaders = <String>[
  'Name',
  'Category',
  'Unit',
  'Description',
  'Cost Price (ETB)',
  'Selling Price (ETB)',
  'Low Stock Threshold',
  'Track Expiry (yes/no)',
  'Initial Stock Quantity',
  'Allow Price Override',
];

/// One fully-validated CSV row, ready to be upserted.
class CsvImportItem {
  /// Spreadsheet row number (1 = header, so the first data row is 2).
  final int rowNumber;
  final String name;
  final String? description;
  final String? category;
  final String unit;

  /// ETB minor units (Birr × 100), parsed from major units in the file.
  final int costPrice;
  final int sellingPrice;
  final int? lowStockThreshold;
  final bool trackExpiry;
  final double initialStock;
  final bool allowPriceOverride;

  const CsvImportItem({
    required this.rowNumber,
    required this.name,
    required this.description,
    required this.category,
    required this.unit,
    required this.costPrice,
    required this.sellingPrice,
    required this.lowStockThreshold,
    required this.trackExpiry,
    required this.initialStock,
    required this.allowPriceOverride,
  });
}

/// A row that failed validation, with the spreadsheet row number it came from.
class CsvImportError {
  final int rowNumber;
  final String reason;

  const CsvImportError(this.rowNumber, this.reason);
}

/// Maps a parser-produced English reason to its localized display text. The
/// parser stays pure (English) so its logic stays testable; only the UI maps
/// the reasons to the user's language.
String csvImportReasonLabel(AppLocalizations l10n, String reason) {
  switch (reason) {
    case 'Could not read this file as CSV':
      return l10n.csvReadFailed;
    case 'The file is empty':
      return l10n.csvEmptyFile;
    case 'Header row not recognized — use the template':
      return l10n.csvHeaderNotRecognized;
    case 'Name is required':
      return l10n.csvNameRequired;
    case 'Unit is required':
      return l10n.csvUnitRequired;
    case 'Cost Price (ETB) must be a number ≥ 0':
      return l10n.csvCostPriceInvalid;
    case 'Selling Price (ETB) must be a number ≥ 0':
      return l10n.csvSellingPriceInvalid;
    case 'Low Stock Threshold must be a whole number':
      return l10n.csvLowStockInvalid;
    case 'Track Expiry must be "yes" or "no"':
      return l10n.csvTrackExpiryInvalid;
    case 'Initial Stock Quantity must be a number ≥ 0':
      return l10n.csvInitialStockInvalid;
    case 'Allow Price Override must be "yes" or "no"':
      return l10n.csvAllowOverrideInvalid;
    default:
      return reason;
  }
}

class CsvParseResult {
  final List<CsvImportItem> items;
  final List<CsvImportError> errors;

  const CsvParseResult({required this.items, required this.errors});

  bool get hasItems => items.isNotEmpty;
}

/// Parses an imported `.csv` into validated rows. Pure — no database access —
/// so the matching/commit rules can be tested independently.
class CsvImportParser {
  const CsvImportParser();

  CsvParseResult parse(String input) {
    final text = input.replaceFirst(RegExp(r'^\uFEFF'), '');

    List<List<dynamic>> rows;
    try {
      rows = Csv().decode(text);
    } catch (_) {
      return const CsvParseResult(
        items: [],
        errors: [CsvImportError(0, 'Could not read this file as CSV')],
      );
    }

    if (rows.isEmpty) {
      return const CsvParseResult(
        items: [],
        errors: [CsvImportError(0, 'The file is empty')],
      );
    }

    // The template's first data-bearing row is the header. When a foreign
    // header is detected, bail with one file-level error instead of mangling
    // rows into wrong columns.
    final header = _cell(rows.first, 0).toLowerCase();
    if (header.isEmpty || !header.contains('name')) {
      return const CsvParseResult(
        items: [],
        errors: [
          CsvImportError(1, 'Header row not recognized — use the template'),
        ],
      );
    }

    final items = <CsvImportItem>[];
    final errors = <CsvImportError>[];

    for (var index = 1; index < rows.length; index++) {
      final row = rows[index];
      final rowNumber = index + 1;

      final isBlank = row
          .every((c) => c == null || c.toString().trim().isEmpty);
      if (isBlank) {
        continue; // fully blank line
      }

      final name = _cell(row, 0);
      if (name.isEmpty) {
        errors.add(CsvImportError(rowNumber, 'Name is required'));
        continue;
      }

      final unit = _cell(row, 2);
      if (unit.isEmpty) {
        errors.add(CsvImportError(rowNumber, 'Unit is required'));
        continue;
      }

      final costPrice = _parseMoney(_cell(row, 4));
      if (costPrice == null) {
        errors.add(
            CsvImportError(rowNumber, 'Cost Price (ETB) must be a number ≥ 0'));
        continue;
      }

      final sellingPrice = _parseMoney(_cell(row, 5));
      if (sellingPrice == null) {
        errors.add(CsvImportError(
            rowNumber, 'Selling Price (ETB) must be a number ≥ 0'));
        continue;
      }

      final lowStock = _parseOptionalInt(_cell(row, 6));
      if (_cell(row, 6).isNotEmpty && lowStock == null) {
        errors.add(CsvImportError(
            rowNumber, 'Low Stock Threshold must be a whole number'));
        continue;
      }

      final trackExpiry = _parseYesNo(_cell(row, 7));
      if (trackExpiry == null) {
        errors.add(CsvImportError(
            rowNumber, 'Track Expiry must be "yes" or "no"'));
        continue;
      }

      final initialStock = _parseOptionalDouble(_cell(row, 8));
      if (initialStock == null) {
        errors.add(CsvImportError(
            rowNumber, 'Initial Stock Quantity must be a number ≥ 0'));
        continue;
      }

      final allowOverride = _parseOptionalBool(_cell(row, 9));
      if (allowOverride == null) {
        errors.add(CsvImportError(
            rowNumber, 'Allow Price Override must be "yes" or "no"'));
        continue;
      }

      final category = _cell(row, 1);
      final description = _cell(row, 3);

      items.add(CsvImportItem(
        rowNumber: rowNumber,
        name: name,
        description: description.isEmpty ? null : description,
        category: category.isEmpty ? null : category,
        unit: unit,
        costPrice: costPrice,
        sellingPrice: sellingPrice,
        lowStockThreshold: lowStock,
        trackExpiry: trackExpiry,
        initialStock: initialStock,
        allowPriceOverride: allowOverride,
      ));
    }

    return CsvParseResult(items: items, errors: errors);
  }

  String _cell(List<dynamic> row, int index) {
    if (index >= row.length) return '';
    final value = row[index];
    return value == null ? '' : value.toString().trim();
  }

  int? _parseMoney(String cell) {
    if (cell.isEmpty) return null;
    final value = double.tryParse(cell);
    if (value == null || value < 0) return null;
    return toMinorUnits(value);
  }

  int? _parseOptionalInt(String cell) {
    if (cell.isEmpty) return null;
    return int.tryParse(cell);
  }

  double? _parseOptionalDouble(String cell) {
    if (cell.isEmpty) return 0;
    final value = double.tryParse(cell);
    if (value == null || value < 0) return null;
    return value;
  }

  bool? _parseYesNo(String cell) {
    switch (cell.toLowerCase()) {
      case 'yes':
        return true;
      case 'no':
        return false;
      case '':
        return false;
      default:
        return null;
    }
  }

  bool? _parseOptionalBool(String cell) {
    switch (cell.toLowerCase()) {
      case 'yes':
      case 'true':
      case '1':
        return true;
      case 'no':
      case 'false':
      case '0':
      case '':
        return false;
      default:
        return null;
    }
  }
}