import 'dart:js_interop';
import 'dart:typed_data';

import 'package:drift/wasm.dart';
import 'package:web/web.dart' as web;

import '../database.dart';

/// Web: sqlite3 compiled to WASM, persisted in the browser (OPFS / IndexedDB).
///
/// The dictionary is downloaded ONCE, on the first visit, from `sinosphere.db.gz`
/// (written into build/web by scripts/deploy_web.sh; ~30 MB instead of 94 MB), decompressed
/// with the browser's native DecompressionStream, and stored by Drift. Later visits open the
/// stored copy instantly. Progress is shown in the #loader element of web/index.html.
Future<AppDatabase> openDatabase() async {
  final result = await WasmDatabase.open(
    databaseName: 'sinosphere',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
    initializeDatabase: _downloadDatabase,
  );
  // One line in the browser console helps diagnose slow first visits on testers' devices.
  print('[sinosphere] db storage: ${result.chosenImplementation}, missing: ${result.missingFeatures}');
  _status('Setting up dictionary…');
  return AppDatabase(result.resolvedExecutor);
}

/// Removes the #loader overlay; called from main() once startup work (curation apply) is done.
void hideStartupLoader() => _status(null);

void _status(String? text) {
  final el = web.document.getElementById('loader-text');
  if (el == null) return;
  if (text == null) {
    web.document.getElementById('loader')?.remove();
  } else {
    el.textContent = text;
  }
}

Future<Uint8List> _downloadDatabase() async {
  _status('Downloading dictionary… 0%');
  bool isHtml(web.Response r) => (r.headers.get('content-type') ?? '').contains('text/html');
  var resp = await web.window.fetch('sinosphere.db.gz'.toJS).toDart;
  var gz = true;
  if (!resp.ok || isHtml(resp)) {
    // Fallback (e.g. `flutter run -d chrome`): the uncompressed Flutter asset.
    resp = await web.window.fetch('assets/assets/sinosphere.db'.toJS).toDart;
    gz = false;
    if (!resp.ok || isHtml(resp)) throw StateError('Could not download the dictionary (${resp.status})');
  }
  final total = int.tryParse(resp.headers.get('content-length') ?? '') ?? 0;

  // Read the (compressed) body, reporting progress.
  final chunks = <Uint8List>[];
  var got = 0;
  final reader = resp.body!.getReader() as web.ReadableStreamDefaultReader;
  while (true) {
    final r = await reader.read().toDart;
    if (r.done) break;
    final chunk = (r.value as JSUint8Array).toDart;
    chunks.add(chunk);
    got += chunk.length;
    _status(total > 0
        ? 'Downloading dictionary… ${(got * 100 / total).floor()}%'
        : 'Downloading dictionary… ${(got / 1048576).toStringAsFixed(0)} MB');
  }
  final raw = _concat(chunks, got);

  // Hosts may already have decoded it (Content-Encoding); only gunzip real gzip bytes.
  if (!gz || raw.length < 2 || raw[0] != 0x1f || raw[1] != 0x8b) return raw;

  _status('Preparing dictionary…');
  final ds = web.DecompressionStream('gzip');
  final out = web.Response(web.Blob([raw.toJS].toJS).stream().pipeThrough(
      web.ReadableWritablePair(readable: ds.readable, writable: ds.writable)));
  final buf = await out.arrayBuffer().toDart;
  return buf.toDart.asUint8List();
}

Uint8List _concat(List<Uint8List> parts, int len) {
  final out = Uint8List(len);
  var o = 0;
  for (final p in parts) {
    out.setRange(o, o + p.length, p);
    o += p.length;
  }
  return out;
}

/// Reads a bundled text asset bypassing the browser HTTP cache (`no-store`), for small data
/// files that change between deploys. Browsers that visited while assets were served with a
/// long max-age would otherwise keep reading the old copy.
Future<String> loadFreshAsset(String path) async {
  final resp = await web.window
      .fetch('assets/$path'.toJS, web.RequestInit(cache: 'no-store'))
      .toDart;
  if (!resp.ok) throw StateError('HTTP ${resp.status} for $path');
  return (await resp.text().toDart).toDart;
}
