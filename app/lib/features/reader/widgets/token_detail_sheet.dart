import '../../../core/services/tts_service.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/services/compound_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/services/lang_mode_provider.dart';
import '../../dict_card/dict_card_provider.dart';
import '../../dict_card/widgets/word_enrichment.dart';
import '../../dict_card/widgets/bookmark_button.dart';
import '../../shell/app_shell.dart';
import '../../practice/practice_screen.dart';
import '../models/token.dart';
import '../../../core/widgets/web_selectable.dart';

class TokenDetailSheet extends ConsumerWidget {
  final Token token;
  final ScrollController scrollController;
  /// Called instead of popping the route when the sheet's actions finish. Set when the sheet
  /// is shown inline (desktop Reader panel) rather than as a bottom sheet.
  final VoidCallback? onDone;

  const TokenDetailSheet({
    super.key, required this.token, required this.scrollController, this.onDone,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c        = context.colors;
    final t        = AppLocalizations.of(context);
    final chars    = token.text.split('');
    final isKorean = ref.watch(langModeProvider) == LangMode.korean;

    return WebSelectable(child: ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        // Handle + practice button row
        Row(children: [
          const Spacer(),
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(2))),
          const Spacer(),
          SpeakButton(text: token.text,
              lang: isKorean ? SpeakLang.ko : SpeakLang.zh),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => PracticeScreen(
                symbol:     token.simplified ?? token.text,
                pinyin:     token.pinyin,
                hanViet:    token.hanViet,
                englishDef: token.englishDef,
                wordId:     token.isCompound ? token.wordId : null,
              ),
            )),
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(Icons.edit_outlined, color: c.textMuted, size: 24),
            ),
          ),
        ]),
        const SizedBox(height: 20),

        // Hero text
        Text(token.text,
            style: TextStyle(color: c.text, fontSize: 48,
                fontWeight: FontWeight.w700, height: 1.1)),
        const SizedBox(height: 12),

        if (isKorean) ...[
          // Romaja (indigo)
          if (token.romaja != null)
            Text(token.romaja!,
                style: const TextStyle(color: Color(0xFF818CF8), fontSize: 20,
                    fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          // Tappable hanja character chips — only for Sino-Korean tokens
          if (token.simplified != null && token.simplified != token.text) ...[
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Text('${t.readerHanjaLabel}  ', style: TextStyle(color: c.textMuted, fontSize: 11,
                  fontWeight: FontWeight.w600)),
              ...token.simplified!.split('').map((ch) => GestureDetector(
                onTap: () {
                  onDone != null ? onDone!() : Navigator.pop(context);
                  ref.read(langModeProvider.notifier).set(LangMode.chinese);
                  ref.read(activeSymbolProvider.notifier).set(ch);
                  ref.read(tabIndexProvider.notifier).set(0);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.hanviet.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.hanviet.withAlpha(80)),
                  ),
                  child: Text(ch, style: const TextStyle(
                      color: AppTheme.hanviet, fontSize: 24, fontWeight: FontWeight.w700)),
                ),
              )),
            ]),
          ],
        ] else ...[
          // HV + pinyin (Chinese mode)
          Row(crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic, children: [
            Flexible(child: Text(token.hanViet,
                style: const TextStyle(color: AppTheme.hanviet, fontSize: 20,
                    fontWeight: FontWeight.w900, letterSpacing: 1),
                softWrap: true)),
            const SizedBox(width: 12),
            Flexible(child: Text(token.pinyin,
                style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 14))),
          ]),
          // Tappable character row
          const SizedBox(height: 8),
          Wrap(
            spacing: 4, runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: chars.map((ch) => GestureDetector(
              onTap: () {
                onDone != null ? onDone!() : Navigator.pop(context);
                ref.read(activeSymbolProvider.notifier).set(ch);
                ref.read(tabIndexProvider.notifier).set(0);
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8), color: Colors.transparent),
                child: Text(ch, style: TextStyle(
                    color: c.text, fontSize: 36, fontWeight: FontWeight.w700, height: 1.1)),
              ),
            )).toList(),
          ),
        ],
        const SizedBox(height: 8),

        DefText(token.isCompound ? token.wordId : null, token.englishDef,
            symbol: token.simplified ?? token.text,
            style: TextStyle(color: c.text, fontSize: 14, height: 1.5)),

        if (token.wordId != null) ...[
          const SizedBox(height: 10),
          BookmarkButton(wordId: token.wordId!),
          WordEnrichmentSection(
            wordId:     token.wordId!,
            simplified: token.text,
            pinyin:     token.pinyin,
            englishDef: token.englishDef,
          ),
        ],

        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: c.surf, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border, width: 0.5),
          ),
          child: Row(children: [
            Icon(Icons.touch_app_outlined, size: 14, color: c.textMuted),
            const SizedBox(width: 8),
            Expanded(child: Text(
              isKorean
                  ? t.readerTapHanjaHint
                  : t.readerTapCharHint,
              style: TextStyle(color: c.textMuted, fontSize: 11),
            )),
          ]),
        ),
      ],
    ));
  }
}
