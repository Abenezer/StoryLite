import 'package:material_ui/material_ui.dart';

/// Canonical display labels for the cash transaction `type` values (ADR-0011).
const cashTypeLabels = <String, String>{
  'sale': 'Sale',
  'customer_payment': 'Customer payment',
  'expense': 'Expense',
  'owner_withdrawal': 'Owner withdrawal',
  'owner_deposit': 'Owner deposit',
  'refund': 'Refund',
  'other': 'Other',
};

/// Direction arrow used on ledger rows and the book-transaction button.
IconData cashDirectionIcon({required bool isIn}) =>
    isIn ? Icons.call_received : Icons.call_made;
