import 'package:material_ui/material_ui.dart';
import 'package:storylite/l10n/app_localizations.dart';

/// Canonical display labels for the cash transaction `type` values (ADR-0011).
String cashTypeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case 'sale':
      return l10n.sale;
    case 'customer_payment':
      return l10n.customerPayment;
    case 'expense':
      return l10n.expense;
    case 'owner_withdrawal':
      return l10n.ownerWithdrawal;
    case 'owner_deposit':
      return l10n.ownerDeposit;
    case 'refund':
      return l10n.refund;
    case 'other':
      return l10n.other;
    default:
      return type;
  }
}

/// Direction arrow used on ledger rows and the book-transaction button.
IconData cashDirectionIcon({required bool isIn}) =>
    isIn ? Icons.call_received : Icons.call_made;