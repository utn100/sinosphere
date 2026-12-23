import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Variable;
import '../database/database.dart';
import 'database_provider.dart';
import 'curation_provider.dart';
import 'lang_mode_provider.dart';
import 'ui_lang_provider.dart';

/// Definition of a compound word in the UI language. Vietnamese mode prefers the audited
/// Vietnamese definition (stored in `vietnamese_note` by `applyCompoundCuration`) and falls
/// back to the English one when a word hasn't been curated yet.
extension CompoundWordText on CompoundWord {
  String defIn(UiLang lang) {
    final vn = vietnameseNote?.trim();
    return lang == UiLang.vi && vn != null && vn.isNotEmpty ? vn : englishDef;
  }
}

/// `Text` showing a compound's definition in the UI language (optionally truncated).
class CompoundDef extends ConsumerWidget {
  final CompoundWord word;
  final TextStyle? style;
  final int? maxChars, maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  const CompoundDef(this.word,
      {super.key, this.style, this.maxChars, this.maxLines, this.overflow, this.textAlign});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var s = word.defIn(ref.watch(uiLangProvider));
    if (maxChars != null && s.length > maxChars!) s = '${s.substring(0, maxChars!)}…';
    return Text(s, style: style, maxLines: maxLines, overflow: overflow, textAlign: textAlign);
  }
}

/// Audited Vietnamese definition for a compound word id (null if not curated / not found).
final compoundViProvider = FutureProvider.autoDispose.family<String?, String>((ref, id) async {
  final db = ref.read(databaseProvider);
  final rows = await db.customSelect(
    'SELECT vietnamese_note FROM compound_words WHERE id = ?',
    variables: [Variable.withString(id)],
  ).get();
  final v = rows.isEmpty ? null : rows.first.readNullable<String>('vietnamese_note')?.trim();
  return (v == null || v.isEmpty) ? null : v;
});

/// Definition text for places that only have a word's id + English definition (search
/// results, reader popups, collection rows, practice). In Vietnamese mode (Chinese words):
///   1. the audited compound definition (by [id]), else
///   2. for a single character ([symbol]), the curated character definition (Stories tab), else
///   3. [fallback] (English).
class DefText extends ConsumerWidget {
  final String? id;
  final String fallback;
  final String? symbol;
  final TextStyle? style;
  final int? maxChars, maxLines;
  final TextOverflow? overflow;
  const DefText(this.id, this.fallback,
      {super.key, this.symbol, this.style, this.maxChars, this.maxLines, this.overflow});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var s = fallback;
    if (ref.watch(uiLangProvider) == UiLang.vi &&
        ref.watch(langModeProvider) == LangMode.chinese) {
      String? vi;
      if (id != null && id!.isNotEmpty) {
        vi = ref.watch(compoundViProvider(id!)).asData?.value;
      }
      final sym = symbol;
      if (vi == null && sym != null && sym.runes.length == 1) {
        final cur = ref.watch(curationProvider).asData?.value;
        final d = cur?.englishDef(sym, '', UiLang.vi) ?? '';
        if (d.isNotEmpty) vi = d;
      }
      s = vi ?? fallback;
    }
    if (maxChars != null && s.length > maxChars!) s = '${s.substring(0, maxChars!)}…';
    return Text(s, style: style, maxLines: maxLines, overflow: overflow);
  }
}
