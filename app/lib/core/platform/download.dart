// Save bytes as a file: a browser download on web, unsupported elsewhere.
export 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
