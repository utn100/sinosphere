import 'package:flutter_tts/flutter_tts.dart';

/// Speaks through the platform TTS engine (Google TTS on Android).
class TtsEngine {
  final FlutterTts _tts = FlutterTts();
  void Function()? _onDone;

  TtsEngine() {
    void done() { final cb = _onDone; _onDone = null; cb?.call(); }
    _tts.setCompletionHandler(done);
    _tts.setCancelHandler(done);
    _tts.setErrorHandler((_) => done());
  }

  Future<bool> hasVoice(String code) async =>
      (await _tts.isLanguageAvailable(code)) == true;

  /// [rate] uses the web scale (1.0 = normal); Android's normal is 0.5.
  Future<void> speak(String text, String code, double rate, void Function() onDone) async {
    _onDone = null; // don't let the clip being cut off report as the new one finishing
    await _tts.stop();
    await _tts.setLanguage(code);
    await _tts.setSpeechRate(rate * 0.5);
    _onDone = onDone;
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
