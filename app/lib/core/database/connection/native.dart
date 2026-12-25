import 'dart:io';
import 'dart:isolate';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' show getDatabasesPath;
import '../database.dart';

Future<AppDatabase> openDatabase() async {
  final dbDir  = await getDatabasesPath();
  final dbPath = join(dbDir, 'sinosphere.db');

  if (!await File(dbPath).exists()) {
    // Load asset bytes on main isolate (rootBundle requires it), then
    // write to disk on a background isolate to avoid blocking the UI.
    final data  = await rootBundle.load('assets/sinosphere.db');
    final bytes = data.buffer.asUint8List();
    await Isolate.run(() async {
      await File(dbPath).writeAsBytes(bytes, flush: true);
    });
  }

  return AppDatabase(SqfliteQueryExecutor.inDatabaseFolder(path: 'sinosphere.db'));
}

/// No-op on native (the platform splash screen covers startup).
void hideStartupLoader() {}

/// Native: assets ship inside the app package, there is no HTTP cache to bypass.
Future<String> loadFreshAsset(String path) => rootBundle.loadString(path);
