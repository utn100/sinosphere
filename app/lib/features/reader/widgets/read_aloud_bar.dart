import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../sentences.dart';

/// ▶ / ⏸ / ⏹ and a speed chip for reading the Reader passage aloud, sentence by sentence.
class ReadAloudBar extends ConsumerWidget {
  final List<SentenceSpan> sentences;
  final SpeakLang lang;
  const ReadAloudBar({super.key, required this.sentences, required this.lang});

  Future<void> _play(BuildContext context, TtsService tts) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (!await tts.isAvailable(lang)) {
      messenger?.showSnackBar(SnackBar(content: Text(t.speakNoVoice(
          lang == SpeakLang.zh ? t.speakLangChinese : t.speakLangKorean))));
      return;
    }
    await tts.speakQueue([for (final s in sentences) s.text], lang: lang);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    final tts = ref.watch(ttsProvider);
    if (sentences.isEmpty) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: Listenable.merge([tts.queueIndex, tts.queuePaused, tts.rate]),
      builder: (context, _) {
        final active = tts.queueIndex.value != null;
        final paused = tts.queuePaused.value;
        final playing = active && !paused;

        Widget btn({required IconData icon, required String tip, required VoidCallback onTap,
            bool primary = false}) =>
          Tooltip(
            message: tip,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primary ? AppTheme.hanviet.withAlpha(36) : c.surf,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 22,
                      color: primary ? AppTheme.hanviet : c.textMuted),
                ),
              ),
            ),
          );

        final rate = tts.rate.value;
        return Row(mainAxisSize: MainAxisSize.min, children: [
          Tooltip(
            message: t.ttsSpeed,
            child: GestureDetector(
              onTap: tts.cycleRate,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.surf, borderRadius: BorderRadius.circular(10)),
                  child: Text('${rate == 1.0 ? '1' : rate.toString()}×',
                      style: TextStyle(color: c.textMuted, fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (active) ...[
            btn(icon: Icons.stop_rounded, tip: t.readerStop, onTap: tts.stop),
            const SizedBox(width: 6),
          ],
          btn(
            primary: true,
            icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            tip: playing ? t.readerPause : (paused ? t.readerResume : t.readerReadAloud),
            onTap: () {
              if (playing) {
                tts.pauseQueue();
              } else if (paused) {
                tts.resumeQueue();
              } else {
                _play(context, tts);
              }
            },
          ),
        ]);
      },
    );
  }
}
