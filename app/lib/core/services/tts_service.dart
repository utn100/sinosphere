import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../platform/tts_engine.dart';

/// Language of the text being spoken.
enum SpeakLang {
  zh('zh-CN'),
  ko('ko-KR');

  final String code;
  const SpeakLang(this.code);
}

const _kRateKey = 'sinosphere_tts_rate';

/// Speaks characters, words and whole passages with the device's own voices. Kept behind
/// this small API so pre-recorded or cloud audio can replace it later.
class TtsService {
  /// Speeds offered to the user (1.0 = the engine's normal speed).
  static const rates = [0.6, 0.8, 1.0];

  final TtsEngine _engine = TtsEngine();
  final Set<SpeakLang> _known = {};
  int _gen = 0;

  /// Text currently being spoken by a single-word button (null when idle).
  final ValueNotifier<String?> speaking = ValueNotifier(null);

  /// Current speed, shared by word buttons and passage reading. Persisted.
  final ValueNotifier<double> rate = ValueNotifier(0.8);

  /// Passage queue: index of the sentence being read (null when no passage is active),
  /// and whether it is paused on that sentence.
  final ValueNotifier<int?> queueIndex = ValueNotifier(null);
  final ValueNotifier<bool> queuePaused = ValueNotifier(false);
  List<String> _queue = const [];
  SpeakLang _queueLang = SpeakLang.zh;

  TtsService() {
    SharedPreferences.getInstance().then((p) {
      final r = p.getDouble(_kRateKey);
      if (r != null && rates.contains(r)) rate.value = r;
    }).catchError((_) {});
  }

  Future<void> setRate(double r) async {
    rate.value = r;
    final p = await SharedPreferences.getInstance();
    await p.setDouble(_kRateKey, r);
  }

  /// Next speed in [rates], wrapping around.
  Future<void> cycleRate() {
    final i = rates.indexOf(rate.value);
    return setRate(rates[(i + 1) % rates.length]);
  }

  /// Whether the device has a voice for [lang]. Positive results are cached.
  Future<bool> isAvailable(SpeakLang lang) async {
    if (_known.contains(lang)) return true;
    try {
      final ok = await _engine.hasVoice(lang.code);
      if (ok) _known.add(lang);
      return ok;
    } catch (_) {
      return true; // can't tell — try to speak rather than block the user
    }
  }

  /// Speak one character or word. Ends any passage being read.
  Future<void> speak(String text, {required SpeakLang lang}) async {
    final s = text.trim();
    if (s.isEmpty) return;
    _endQueue();
    final gen = ++_gen;
    speaking.value = s;
    try {
      await _engine.speak(s, lang.code, rate.value, () {
        if (gen == _gen) speaking.value = null;
      });
    } catch (e) {
      debugPrint('TTS failed: $e');
      if (gen == _gen) speaking.value = null;
    }
  }

  /// Read [sentences] one after another, starting at [startAt]. Each sentence is spoken
  /// whole, so the engine keeps natural phrasing and tone changes.
  Future<void> speakQueue(List<String> sentences,
      {required SpeakLang lang, int startAt = 0}) async {
    _queue = List.unmodifiable(sentences);
    _queueLang = lang;
    speaking.value = null;
    queuePaused.value = false;
    await _playFrom(startAt);
  }

  Future<void> _playFrom(int i) async {
    if (i < 0 || i >= _queue.length) {
      _endQueue();
      return;
    }
    final gen = ++_gen;
    queueIndex.value = i;
    try {
      await _engine.speak(_queue[i], _queueLang.code, rate.value, () {
        if (gen == _gen) _playFrom(i + 1);
      });
    } catch (e) {
      debugPrint('TTS failed: $e');
      if (gen == _gen) _endQueue();
    }
  }

  /// Pause on the current sentence; [resumeQueue] replays it from its start.
  Future<void> pauseQueue() async {
    if (queueIndex.value == null) return;
    _gen++;
    queuePaused.value = true;
    await _engine.stop();
  }

  Future<void> resumeQueue() async {
    final i = queueIndex.value;
    if (i == null) return;
    queuePaused.value = false;
    await _playFrom(i);
  }

  void _endQueue() {
    _queue = const [];
    queueIndex.value = null;
    queuePaused.value = false;
  }

  /// Stop everything (word or passage).
  Future<void> stop() async {
    _gen++;
    speaking.value = null;
    _endQueue();
    await _engine.stop();
  }
}

final ttsProvider = Provider<TtsService>((ref) {
  final tts = TtsService();
  ref.onDispose(tts.stop);
  return tts;
});
