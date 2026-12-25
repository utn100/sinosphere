// Device text-to-speech: flutter_tts on Android/iOS, the browser's speechSynthesis on web.
export 'tts_engine_native.dart' if (dart.library.js_interop) 'tts_engine_web.dart';
