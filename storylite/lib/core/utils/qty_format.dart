/// Formats a quantity for display, dropping the decimal when it is a whole
/// number: 10 → `10`, 10.5 → `10.5`.
String formatQty(double qty) =>
    qty == qty.roundToDouble() ? qty.toStringAsFixed(0) : qty.toString();
