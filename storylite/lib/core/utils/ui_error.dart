import '../../l10n/app_localizations.dart';

/// Maps known business-rule exception messages (thrown by services without a
/// BuildContext) to their localized display text. Unknown messages fall back
/// to the raw `Error: {error}` formatting.
String localizedErrorMessage(AppLocalizations l10n, Object error) {
  final text = error.toString();

  final stockMatch = RegExp(
          r'Insufficient stock for (.+): have ([0-9.]+) ([^\s,]+), need ([0-9.]+) ([^\s,]+)')
      .firstMatch(text);
  if (stockMatch != null) {
    return l10n.insufficientStock(
      stockMatch.group(1)!,
      stockMatch.group(2)!,
      stockMatch.group(4)!,
      stockMatch.group(5)!,
    );
  }

  if (text.contains('Adjustment would result in negative stock')) {
    return l10n.negativeStockError;
  }
  if (text.contains('Sale is already voided')) {
    return l10n.saleAlreadyVoided;
  }
  return l10n.errorDetail(text);
}