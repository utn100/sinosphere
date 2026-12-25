import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';

/// 🔊 button that speaks [text] with the device voice for [lang].
/// Pass [boxColor] to draw it inside a rounded box (matching boxed action icons);
/// otherwise it's a bare icon with [padding].
class SpeakButton extends ConsumerStatefulWidget {
  final String text;
  final SpeakLang lang;
  final double size;
  final Color? color;
  final Color? boxColor;
  final EdgeInsets padding;

  const SpeakButton({
    super.key,
    required this.text,
    required this.lang,
    this.size = 24,
    this.color,
    this.boxColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 6),
  });

  @override
  ConsumerState<SpeakButton> createState() => _SpeakButtonState();
}

class _SpeakButtonState extends ConsumerState<SpeakButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600));
  late final TtsService _tts = ref.read(ttsProvider);
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _tts.speaking.addListener(_onSpeaking);
  }

  void _onSpeaking() {
    final active = _tts.speaking.value == widget.text.trim();
    if (active == _active || !mounted) return;
    setState(() => _active = active);
    if (active) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _tts.speaking.removeListener(_onSpeaking);
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (!await _tts.isAvailable(widget.lang)) {
      messenger?.showSnackBar(SnackBar(content: Text(t.speakNoVoice(
          widget.lang == SpeakLang.zh ? t.speakLangChinese : t.speakLangKorean))));
      return;
    }
    await _tts.speak(widget.text, lang: widget.lang);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = widget.color ?? c.textMuted;
    final Widget icon = FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.35).animate(_pulse),
      child: Icon(_active ? Icons.volume_up : Icons.volume_up_outlined,
          color: _active ? AppTheme.hanviet : color, size: widget.size),
    );
    return Tooltip(
      message: AppLocalizations.of(context).speakTooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: widget.boxColor != null
            ? Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: widget.boxColor, borderRadius: BorderRadius.circular(10)),
                child: icon,
              )
            : Padding(padding: widget.padding, child: icon),
      ),
    );
  }
}
