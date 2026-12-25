import '../../../core/services/tts_service.dart';
import '../../../core/widgets/speak_button.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/database.dart';
import '../../../l10n/app_localizations.dart';
import 'copy_link_button.dart';

class CharacterHero extends StatelessWidget {
  final Character character;
  /// Curated Hán-Việt (falls back to the DB value) — same lookup the picture tiles use.
  final String hanViet;
  /// Curated English definition (falls back to the DB value).
  final String englishDef;
  /// Curated pinyin readings (falls back to the DB value).
  final String pinyin;
  final int? hskLevel;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback? onPracticeTap;
  final GlobalKey? bookmarkButtonKey;
  /// Opens every character with the same Hán-Việt reading.
  final VoidCallback? onHanVietTap;
  /// Shareable link to this card (web); shows a copy-link button when set.
  final String Function()? link;
  /// Today's "character of the day".
  final bool isCharOfDay;

  const CharacterHero({
    super.key,
    required this.character,
    required this.hanViet,
    required this.englishDef,
    required this.pinyin,
    required this.hskLevel,
    required this.isBookmarked,
    required this.onBookmarkTap,
    this.onPracticeTap,
    this.bookmarkButtonKey,
    this.onHanVietTap,
    this.link,
    this.isCharOfDay = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [c.cardBg, c.surf],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(character.symbol,
                            style: TextStyle(color: c.text, fontSize: 72,
                                fontWeight: FontWeight.w700, height: 1.0)),
                        const SizedBox(width: 12),
                        Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.heroPinyinLabel,
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Flexible(child: Text(pinyin, maxLines: 2, overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: const Color(0xFF38BDF8),
                                    fontSize: pinyin.length > 9 ? 15 : 20,
                                    fontWeight: FontWeight.w500))),
                            SpeakButton(text: character.symbol, lang: SpeakLang.zh),
                          ]),
                        ])),
                      ],
                    ),
                  ],
                ),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                // HSK badge shares the bookmark's row (keeps the card shorter)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (hskLevel != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.hanviet.withAlpha(38),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('HSK $hskLevel',
                          style: const TextStyle(color: AppTheme.hanviet,
                              fontSize: 10, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                  ],
                  GestureDetector(
                    onTap: onBookmarkTap,
                    child: Container(
                      key: bookmarkButtonKey,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: c.surf, borderRadius: BorderRadius.circular(14)),
                      child: Icon(
                        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: isBookmarked ? AppTheme.hanviet : c.textMuted,
                        size: 24,
                      ),
                    ),
                  ),
                ]),
                // Link + practice share one row
                if (link != null || onPracticeTap != null) ...[
                  const SizedBox(height: 8),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    if (link != null) CopyLinkButton(link: link!),
                    if (link != null && onPracticeTap != null) const SizedBox(width: 8),
                    if (onPracticeTap != null)
                      GestureDetector(
                        onTap: onPracticeTap,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: c.surf, borderRadius: BorderRadius.circular(14)),
                          child: Icon(Icons.edit_outlined, color: c.textMuted, size: 24),
                        ),
                      ),
                  ]),
                ],
              ]),
            ],
          ),
          if (isCharOfDay) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.coral.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.coral.withAlpha(80)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.wb_sunny_outlined, size: 13, color: AppTheme.coral),
                const SizedBox(width: 5),
                Text(t.charOfDayBadge,
                    style: const TextStyle(color: AppTheme.coral, fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ]),
            ),
          ],
          const SizedBox(height: 12),
          Text(englishDef,
              style: TextStyle(color: c.text, fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surf.withAlpha(128), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              _CognateCell(
                  label: t.heroHanViet,
                  value: hanViet.isNotEmpty ? hanViet : '—',
                  onTap: hanViet.isNotEmpty ? onHanVietTap : null,
                  tooltip: t.heroHanVietSameSound(hanViet),
                  flex: 2, // readings like TRƯỜNG need the room; always one line
                  singleLine: true,
                  valueStyle: const TextStyle(color: AppTheme.hanviet, fontSize: 16,
                      fontWeight: FontWeight.w900, letterSpacing: 1)),
              _divider(c.border),
              _CognateCell(label: t.heroKrHanja,  value: character.hangul ?? '—'),
              _divider(c.border),
              _CognateCell(label: t.heroStrokes,
                  value: character.strokeCount > 0 ? '${character.strokeCount}' : '—'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _divider(Color border) =>
      Container(width: 0.5, height: 32, color: border,
          margin: const EdgeInsets.symmetric(horizontal: 8));
}

class _CognateCell extends StatelessWidget {
  final String label, value;
  final TextStyle? valueStyle;
  final VoidCallback? onTap;
  final String? tooltip;
  final int flex;
  /// Keep the value on one line, shrinking it if it still doesn't fit.
  final bool singleLine;
  const _CognateCell({required this.label, required this.value, this.valueStyle,
      this.onTap, this.tooltip, this.flex = 1, this.singleLine = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = valueStyle ??
        TextStyle(color: c.text, fontSize: 12, fontWeight: FontWeight.w600);
    final valueRow = Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min,
        children: [
      singleLine
          ? Text(value, style: style, maxLines: 1, softWrap: false)
          : Flexible(child: Text(value, style: style, textAlign: TextAlign.center)),
      if (onTap != null)
        Icon(Icons.chevron_right, size: 16, color: style.color?.withAlpha(160)),
    ]);
    final cell = Column(children: [
      Text(label, style: TextStyle(color: c.textMuted, fontSize: 9,
          fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      const SizedBox(height: 2),
      singleLine ? FittedBox(fit: BoxFit.scaleDown, child: valueRow) : valueRow,
    ]);
    if (onTap == null) return Expanded(flex: flex, child: cell);
    return Expanded(
      flex: flex,
      child: Tooltip(
        message: tooltip ?? '',
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: cell),
        ),
      ),
    );
  }
}
