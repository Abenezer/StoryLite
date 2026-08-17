/// Extracts the first `Supplier: <name>` line from legacy receiving notes.
///
/// Returns the supplier name and the notes with that line removed, or null if
/// notes contain no such line. A line whose supplier name is blank (e.g.
/// `Supplier:  `) is left alone and yields null. An empty [notes] yields null.
({String name, String? remainingNotes})? extractSupplierFromNotes(String notes) {
  final lines = notes.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (!line.toLowerCase().startsWith('supplier:')) continue;
    final name = line.substring('supplier:'.length).trim();
    if (name.isEmpty) return null;
    final remaining = lines.toList()..removeAt(i);
    final rest = remaining.join('\n').trim();
    return (name: name, remainingNotes: rest.isEmpty ? null : rest);
  }
  return null;
}
