import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinosphere_rosetta/core/database/database.dart';
import 'package:sinosphere_rosetta/core/services/compound_curation_service.dart';
import 'package:sinosphere_rosetta/core/services/compound_text.dart';
import 'package:sinosphere_rosetta/core/services/ui_lang_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('applies audited compound data once per version', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await db.customStatement(
        "INSERT INTO compound_words (id, simplified, pinyin, han_viet, english_def) "
        "VALUES ('x1','通知','tong zhi','OLD','old def')");
    await db.customStatement(
        "CREATE VIRTUAL TABLE words_fts USING fts5(simplified, han_viet, pinyin, english_def, "
        "content='compound_words', content_rowid='rowid', tokenize='unicode61')");
    await db.customStatement("INSERT INTO words_fts(words_fts) VALUES('rebuild')");
    Future<int> hits(String q) async => (await db.customSelect(
        'SELECT rowid FROM words_fts WHERE words_fts MATCH ?', variables: [Variable.withString(q)]).get()).length;
    expect(await hits('old'), 1);

    final n = await applyCompoundCuration(db, prefs);
    expect(n, greaterThan(0));
    final row = await db.customSelect(
        "SELECT han_viet, english_def, vietnamese_note, example_sentence FROM compound_words WHERE simplified='通知'").getSingle();
    expect(row.read<String>('han_viet'), 'THÔNG TRI');
    expect(row.read<String>('english_def'), isNot('old def'));
    expect(row.read<String?>('vietnamese_note'), isNotNull);
    expect(row.read<String?>('example_sentence'), contains('"zh"'));
    // search index follows the audited text
    expect(await hits('old'), 0);
    expect(await hits('notify'), 1);
    expect(await hits('"THÔNG TRI"'), 1);
    await db.customStatement("INSERT INTO words_fts(words_fts) VALUES('integrity-check')");

    final w = await (db.select(db.compoundWords)..where((t) => t.simplified.equals('通知'))).getSingle();
    expect(w.defIn(UiLang.vi), w.vietnameseNote);
    expect(w.defIn(UiLang.en), w.englishDef);

    expect(await applyCompoundCuration(db, prefs), 0); // already applied
    await db.close();

    // A FRESH database (web storage reset / backend switch) must be curated again even though
    // prefs (localStorage) still hold the version from the old database.
    final db2 = AppDatabase(NativeDatabase.memory());
    await db2.customStatement(
        "INSERT INTO compound_words (id, simplified, pinyin, han_viet, english_def) "
        "VALUES ('x1','通知','tong zhi','OLD','old def')");
    expect(await applyCompoundCuration(db2, prefs), greaterThan(0));
    final vi = await db2.customSelect(
        "SELECT vietnamese_note FROM compound_words WHERE simplified='通知'").getSingle();
    expect(vi.read<String?>('vietnamese_note'), isNotNull);
    await db2.close();
  });
}
