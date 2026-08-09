int toMinorUnits(double amount) => (amount * 100).round();

double fromMinorUnits(int amount) => amount / 100.0;

String formatEtb(int amount) =>
    'ETB ${fromMinorUnits(amount).toStringAsFixed(2)}';
