import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

DatabaseConnection connectOnWeb() {
  return DatabaseConnection.delayed(Future(() async {
    final result = await WasmDatabase.open(
      databaseName: 'storylite',
      sqlite3Uri: Uri.parse('sqlite3.wasm'),
      driftWorkerUri: Uri.parse('drift_worker.dart.js'),
    );

    if (result.missingFeatures.isNotEmpty) {
      print('Drift web: using ${result.chosenImplementation} - '
          'missing features: ${result.missingFeatures}');
    }

    return result.resolvedExecutor;
  }));
}
