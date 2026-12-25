import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/database.dart';
import '../../../core/services/curation_provider.dart';
import '../../../core/services/ui_lang_provider.dart';
import '../../../l10n/app_localizations.dart';

String _typeLabel(AppLocalizations t, String type) {
  switch (type) {
    case 'phonetic': return t.tagSound;
    case 'iconic':   return t.tagPictograph;
    default:         return t.tagMeaning;
  }
}

/// One resolved part of a character (curation applied over DB).
class _Part {
  final String symbol, pinyin, hanViet, meaning, type;
  final String? icon;
  const _Part(this.symbol, this.pinyin, this.hanViet, this.meaning, this.type, this.icon);
}

class ComponentTree extends ConsumerWidget {
  final String charSymbol;
  final String charPinyin;
  final List<ComponentWithType> components;
  final String decomposition;
  final void Function(String symbol)? onComponentTap;
  final GlobalKey? firstRowKey;
  /// Shows an "Explore Component Graph" row at the bottom of the card.
  final VoidCallback? onExploreGraph;

  const ComponentTree({
    super.key,
    required this.charSymbol,
    required this.charPinyin,
    required this.components,
    required this.decomposition,
    this.onComponentTap,
    this.firstRowKey,
    this.onExploreGraph,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    final lang = ref.watch(uiLangProvider);
    final cur = ref.watch(curationProvider).asData?.value ?? Curation.empty;

    final parts = components.map((e) {
      final s = e.component.symbol;
      return _Part(
        s,
        e.component.pinyin,
        cur.hanViet(s, e.component.hanViet),
        cur.meaning(s, lang, e.component.englishDef),
        cur.partType(charSymbol, s) ?? e.componentType ?? 'semantic',
        // PAUSED: pictograph tiles are off until the icons are populated.
        // Re-enable by restoring `cur.iconAsset(s)` (and the pubspec asset line).
        // cur.iconAsset(s),
        null,
      );
    }).toList();
    final showStrip = parts.any((p) => p.icon != null);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.cardBg, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(
            child: Text(t.howItsBuilt,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.textMuted, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 1)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: AppTheme.semantic.withAlpha(26),
                borderRadius: BorderRadius.circular(8)),
            child: Text(t.breakdownPill,
                style: const TextStyle(color: AppTheme.semantic, fontSize: 10,
                    fontWeight: FontWeight.w700)),
          ),
        ]),
        if (decomposition.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(decomposition,
              style: TextStyle(color: c.textMuted, fontSize: 11,
                  fontFamily: 'monospace')),
        ],
        const SizedBox(height: 12),
        if (parts.isEmpty)
          Text(t.noComponentData,
              style: TextStyle(color: c.textMuted, fontSize: 13))
        else if (showStrip)
          _Strip(
            parts: parts, lang: lang,
            charSymbol: charSymbol, charPinyin: charPinyin,
            firstKey: firstRowKey, onTap: onComponentTap,
          )
        else
          ...parts.asMap().entries.map((e) => _ComponentRow(
                key: e.key == 0 ? firstRowKey : null,
                part: e.value,
                onTap: onComponentTap != null
                    ? () => onComponentTap!(e.value.symbol)
                    : null,
              )),
        if (onExploreGraph != null) ...[
          const SizedBox(height: 10),
          Material(
            color: AppTheme.semantic.withAlpha(18),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onExploreGraph,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(children: [
                  const Icon(Icons.hub_outlined, color: AppTheme.semantic, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(t.dictExploreComponentGraph,
                        style: const TextStyle(color: AppTheme.semantic, fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.semantic, size: 18),
                ]),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

// ── Picture strip ────────────────────────────────────────────────────────────
class _Strip extends StatelessWidget {
  final List<_Part> parts;
  final UiLang lang;
  final String charSymbol, charPinyin;
  final GlobalKey? firstKey;
  final void Function(String symbol)? onTap;
  const _Strip({
    required this.parts, required this.lang, required this.charSymbol,
    required this.charPinyin, this.firstKey, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final small = parts.length >= 3;
    final w = small ? 58.0 : 80.0;
    Widget op(String s) => Padding(
          padding: EdgeInsets.only(top: w * 0.9 / 2 - 14),
          child: SizedBox(
            width: small ? 14 : 20,
            child: Text(s, textAlign: TextAlign.center,
                style: TextStyle(color: c.textMuted,
                    fontSize: small ? 14 : 22, fontWeight: FontWeight.w300)),
          ),
        );

    final kids = <Widget>[];
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) kids.add(op('+'));
      kids.add(_Tile(
        key: i == 0 ? firstKey : null,
        part: parts[i], width: w, lang: lang,
        onTap: onTap == null ? null : () => onTap!(parts[i].symbol),
      ));
    }
    kids.add(op('='));
    kids.add(_ResultTile(symbol: charSymbol, pinyin: charPinyin, width: w));

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.start,
        runSpacing: 10,
        children: kids,
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final _Part part;
  final double width;
  final UiLang lang;
  final VoidCallback? onTap;
  const _Tile({super.key, required this.part, required this.width,
      required this.lang, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    final col = AppTheme.componentColor(part.type);
    final bg = AppTheme.componentBg(part.type);
    final small = width < 70;
    final picH = width * 0.9;

    final Widget pic = part.icon != null
        ? Padding(
            padding: EdgeInsets.all(width * 0.12),
            child: SvgPicture.asset(part.icon!, fit: BoxFit.contain),
          )
        : Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(part.symbol,
                  style: TextStyle(color: col, fontSize: small ? 26 : 34,
                      fontWeight: FontWeight.w700, height: 1.1)),
              Text(t.noPictureYet,
                  style: TextStyle(color: c.textMuted, fontSize: 8)),
            ]),
          );

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(children: [
          Container(
            width: width - 6, height: picH,
            decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: col.withAlpha(128), width: 1),
            ),
            child: pic,
          ),
          const SizedBox(height: 6),
          Container(
            padding: EdgeInsets.symmetric(horizontal: small ? 5 : 7, vertical: 2),
            decoration: BoxDecoration(
                color: col.withAlpha(51), borderRadius: BorderRadius.circular(8)),
            child: Text(_typeLabel(t, part.type),
                style: TextStyle(color: col, fontSize: small ? 8.5 : 9.5,
                    fontWeight: FontWeight.w800, letterSpacing: 0.4)),
          ),
          const SizedBox(height: 3),
          Text('${part.symbol} ${part.pinyin}',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.text, fontSize: small ? 11 : 12,
                  fontWeight: FontWeight.w700)),
          if (lang == UiLang.vi && part.hanViet.isNotEmpty)
            Text(part.hanViet,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppTheme.hanviet,
                    fontSize: small ? 9 : 10, fontWeight: FontWeight.w800)),
          Text(part.meaning,
              textAlign: TextAlign.center, maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.textSub, fontSize: small ? 9.5 : 10.5)),
        ]),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  final String symbol, pinyin;
  final double width;
  const _ResultTile({required this.symbol, required this.pinyin, required this.width});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: width,
      child: Column(children: [
        Container(
          width: width - 6, height: width * 0.9,
          decoration: BoxDecoration(
            color: c.surf, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border, width: 1),
          ),
          child: Center(child: Text(symbol,
              style: TextStyle(color: c.text, fontSize: width * 0.48,
                  fontWeight: FontWeight.w700, height: 1.1))),
        ),
        const SizedBox(height: 6),
        Text(pinyin, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12,
                fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

// ── Legacy text row (no part has a picture) ──────────────────────────────────
class _ComponentRow extends StatelessWidget {
  final _Part part;
  final VoidCallback? onTap;
  const _ComponentRow({super.key, required this.part, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c   = context.colors;
    final t   = AppLocalizations.of(context);
    final col = AppTheme.componentColor(part.type);
    final bg  = AppTheme.componentBg(part.type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: c.surf, borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: onTap != null ? col.withAlpha(80) : c.border,
              width: onTap != null ? 0.8 : 0.3,
            ),
          ),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                  color: bg, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: col.withAlpha(102), width: 1)),
              child: Center(child: Text(part.symbol,
                  style: TextStyle(color: col, fontSize: 22, fontWeight: FontWeight.w700))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(part.pinyin,
                    style: TextStyle(color: c.text, fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(width: 8),
                if (part.hanViet.isNotEmpty)
                  Text(part.hanViet,
                      style: const TextStyle(color: AppTheme.hanviet, fontSize: 12,
                          fontWeight: FontWeight.w800)),
              ]),
              Text(
                part.meaning,
                style: TextStyle(color: c.textSub, fontSize: 11),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
              child: Text(_typeLabel(t, part.type),
                  style: TextStyle(color: col, fontSize: 9, fontWeight: FontWeight.w800)),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Icon(Icons.arrow_forward_ios, size: 12, color: c.textMuted),
            ],
          ]),
        ),
      ),
    );
  }
}
