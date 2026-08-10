/// Formats a quantity number without trailing `.0` for whole values.
String _formatQty(double q) {
  if (q % 1 == 0) return q.toStringAsFixed(0);
  return q.toString();
}

/// Aggregates quantities by unit symbol and returns a compact string such as
/// `19 kg · 400 pcs`. Items should be `(unitSymbol, quantity)` pairs.
String formatUnitQuantities(List<(String symbol, double quantity)> items) {
  final bySymbol = <String, double>{};
  for (final (symbol, quantity) in items) {
    if (symbol.isEmpty) continue;
    bySymbol[symbol] = (bySymbol[symbol] ?? 0) + quantity;
  }

  final symbols = bySymbol.keys.toList()..sort();
  final parts = symbols
      .map((s) => '${_formatQty(bySymbol[s]!)} $s')
      .toList();
  return parts.join(' · ');
}
