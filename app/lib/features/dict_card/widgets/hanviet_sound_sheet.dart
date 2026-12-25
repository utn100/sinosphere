import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/routing/app_router.dart' show openSoundProvider, linkForSound;
import '../../../core/services/curation_provider.dart';
import '../../../core/services/database_provider.dart';
import '../../../core/services/lang_mode_provider.dart';
import '../../../core/services/ui_lang_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_sheet.dart';
import '../../../core/widgets/layout_mode.dart';
import '../../../l10n/app_localizations.dart';
import '../dict_card_provider.dart' show activeSymbolProvider;
import 'copy_link_button.dart';

/// Vietnamese syllable without its tone mark, keeping the vowel letters (NHẬT → NHÂT,
/// NHẤT → NHÂT), so readings that differ only by tone can be grouped.
String stripVietTone(String s) {
  const groups = {
    'A': 'ÀÁẢÃẠ', 'Ă': 'ẰẮẲẴẶ', 'Â': 'ẦẤẨẪẬ', 'E': 'ÈÉẺẼẸ', 'Ê': 'ỀẾỂỄỆ',
    'I': 'ÌÍỈĨỊ', 'O': 'ÒÓỎÕỌ', 'Ô': 'ỒỐỔỖỘ', 'Ơ': 'ỜỚỞỠỢ', 'U': 'ÙÚỦŨỤ',
    'Ư': 'ỪỨỬỮỰ', 'Y': 'ỲÝỶỸỴ',
  };
  final b = StringBuffer();
  for (final ch in s.toUpperCase().characters) {
    var out = ch;
    for (final e in groups.entries) {
      if (e.value.contains(ch)) {
        out = e.key;
        break;
      }
    }
    b.write(out);
  }
  return b.toString();
}

class HanVietSoundGroup {
  final String sound;
  /// Characters used in at least one dictionary word, most-used first.
  final List<Character> chars;
  /// Rare and traditional forms (no dictionary words), shown on request.
  final List<Character> rare;
  /// Same syllable, other tones: reading -> number of characters.
  final List<MapEntry<String, int>> otherTones;
  const HanVietSoundGroup(this.sound, this.chars, this.rare, this.otherTones);
}

final hanVietSoundProvider =
    FutureProvider.family<HanVietSoundGroup, String>((ref, sound) async {
  final db = ref.read(databaseProvider).characterDao;
  final cur = await ref.read(curationProvider.future);
  final curated = cur.curatedHanViet();

  // DB readings, overridden by the curated reading where there is one (same rule as the card).
  final fromDb = (await db.getByHanViet([sound]))
      .where((e) => cur.hanViet(e.$1.symbol, e.$1.hanViet) == sound)
      .toList();
  final have = {for (final e in fromDb) e.$1.symbol};
  final extraSyms = [
    for (final e in curated.entries)
      if (e.value == sound && !have.contains(e.key)) e.key,
  ];
  final extra = await db.getBySymbols(extraSyms);

  final readings = await db.getHanVietReadings();
  for (final hv in curated.values) {
    readings[hv] = (readings[hv] ?? 0) + 1;
  }
  final base = stripVietTone(sound);
  final others = readings.entries
      .where((e) => e.key != sound && !e.key.contains(' ') && stripVietTone(e.key) == base)
      .toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return HanVietSoundGroup(
    sound,
    [for (final e in fromDb) if (e.$2 > 0) e.$1, ...extra],
    [for (final e in fromDb) if (e.$2 == 0) e.$1],
    others,
  );
});

/// Every character read [sound] in Hán-Việt (side panel on desktop, bottom sheet on phones).
/// URL `/am/<sound>` while open.
Future<void> showHanVietSoundSheet(BuildContext context, String sound) {
  final s = sound.trim().toUpperCase();
  return showAdaptiveSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    routeSound: s,
    builder: (ctx) => AdaptiveScrollSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, ctrl) => _SoundSheetBody(initial: s, scrollController: ctrl),
    ),
  );
}

class _SoundSheetBody extends ConsumerStatefulWidget {
  final String initial;
  final ScrollController scrollController;
  const _SoundSheetBody({required this.initial, required this.scrollController});

  @override
  ConsumerState<_SoundSheetBody> createState() => _SoundSheetBodyState();
}

class _SoundSheetBodyState extends ConsumerState<_SoundSheetBody> {
  late String _sound = widget.initial;
  bool _showRare = false;

  void _switchTo(String s) {
    setState(() {
      _sound = s;
      _showRare = false;
    });
    ref.read(openSoundProvider.notifier).set(s);
    if (widget.scrollController.hasClients) widget.scrollController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    final group = ref.watch(hanVietSoundProvider(_sound));
    final cur = ref.watch(curationProvider).asData?.value ?? Curation.empty;
    final lang = ref.watch(uiLangProvider);

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Center(
          child: Container(
            width: 36, height: 4,
            decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Room for the desktop side panel's close button.
          if (LayoutScope.isExpanded(context)) const SizedBox(width: 32),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.soundSheetTitle,
                  style: TextStyle(color: c.textMuted, fontSize: 11,
                      fontWeight: FontWeight.w700, letterSpacing: 0.8)),
              const SizedBox(height: 2),
              Text(_sound,
                  style: const TextStyle(color: AppTheme.hanviet, fontSize: 28,
                      fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              if (group.asData?.value case final g?)
                Text(t.soundSheetCount(g.chars.length + g.rare.length, _sound),
                    style: TextStyle(color: c.textSub, fontSize: 12)),
            ]),
          ),
          if (kIsWeb) CopyLinkButton(link: () => linkForSound(_sound)),
        ]),
        const SizedBox(height: 14),
        ...group.when(
          loading: () => [
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ],
          error: (e, _) => [Text('$e', style: TextStyle(color: c.textMuted))],
          data: (g) => [
            if (g.chars.isEmpty && g.rare.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(t.soundSheetEmpty, style: TextStyle(color: c.textMuted)),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final ch in [...g.chars, if (_showRare || g.chars.isEmpty) ...g.rare])
                  _CharTile(
                    symbol: ch.symbol,
                    pinyin: cur.pinyin(ch.symbol, ch.pinyin).split('/').first.trim(),
                    meaning: cur.meaning(ch.symbol, lang, ch.englishDef),
                    onTap: () {
                      ref.read(langModeProvider.notifier).set(LangMode.chinese);
                      ref.read(activeSymbolProvider.notifier).set(ch.symbol);
                      Navigator.of(context).maybePop();
                    },
                  ),
              ],
            ),
            if (g.rare.isNotEmpty && g.chars.isNotEmpty && !_showRare)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showRare = true),
                  icon: const Icon(Icons.expand_more, size: 18),
                  label: Text(t.soundSheetShowRare(g.rare.length)),
                ),
              ),
            if (g.otherTones.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(t.soundSheetOtherTones,
                  style: TextStyle(color: c.textMuted, fontSize: 11,
                      fontWeight: FontWeight.w700, letterSpacing: 0.8)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final e in g.otherTones)
                  ActionChip(
                    label: Text(e.key,
                        style: const TextStyle(color: AppTheme.hanviet,
                            fontWeight: FontWeight.w800, fontSize: 12)),
                    backgroundColor: AppTheme.hanviet.withAlpha(20),
                    side: BorderSide(color: AppTheme.hanviet.withAlpha(70)),
                    onPressed: () => _switchTo(e.key),
                  ),
              ]),
            ],
          ],
        ),
      ],
    );
  }
}

class _CharTile extends StatelessWidget {
  final String symbol, pinyin, meaning;
  final VoidCallback onTap;
  const _CharTile({required this.symbol, required this.pinyin, required this.meaning,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 120,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border, width: 0.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(symbol,
                  style: TextStyle(color: c.text, fontSize: 30,
                      fontWeight: FontWeight.w700, height: 1.0)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(pinyin,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(meaning,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.textSub, fontSize: 11, height: 1.25)),
          ]),
        ),
      ),
    );
  }
}
