import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Speaks through the browser's Web Speech API. A fresh utterance per call, so a quick
/// second tap always plays.
class TtsEngine {
  web.SpeechSynthesis get _synth => web.window.speechSynthesis;

  Future<bool> hasVoice(String code) async {
    final voices = _synth.getVoices().toDart;
    if (voices.isEmpty) return true; // voices load lazily — let the browser try
    final prefix = code.substring(0, 2).toLowerCase();
    return voices.any((v) => v.lang.toLowerCase().startsWith(prefix));
  }

  /// [rate]: 1.0 = normal speed.
  Future<void> speak(String text, String code, double rate, void Function() onDone) async {
    _synth.cancel();
    final u = web.SpeechSynthesisUtterance(text)
      ..lang = code
      ..rate = rate;
    final want = code.toLowerCase();
    final matches = _synth.getVoices().toDart
        .where((v) => v.lang.replaceAll('_', '-').toLowerCase() == want)
        .toList();
    if (matches.isNotEmpty) {
      u.voice = matches.firstWhere((v) => v.localService, orElse: () => matches.first);
    }
    u.onend = ((web.Event _) => onDone()).toJS;
    u.onerror = ((web.Event _) => onDone()).toJS;
    _synth.speak(u);
  }

  Future<void> stop() async => _synth.cancel();
}
