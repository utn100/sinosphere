import 'package:drift/wasm.dart';
import 'package:flutter/services.dart';
import '../database.dart';

/// Web: sqlite3 compiled to WASM, persisted in the browser (OPFS / IndexedDB).
/// The shipped DB is copied in on first visit only; later visits open the stored copy.
Future<AppDatabase> openDatabase() async {
  final result = await WasmDatabase.open(
    databaseName: 'sinosphere',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
    initializeDatabase: () async {
      final data = await rootBundle.load('assets/sinosphere.db');
      return data.buffer.asUint8List();
    },
  );
  return AppDatabase(result.resolvedExecutor);
}
