import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinosphere_rosetta/core/database/database.dart';
import 'package:sinosphere_rosetta/core/services/curation_provider.dart';
import 'package:sinosphere_rosetta/core/services/ui_lang_provider.dart';
import 'package:sinosphere_rosetta/core/theme/app_theme.dart';
import 'package:sinosphere_rosetta/features/dict_card/widgets/component_tree.dart';
import 'package:sinosphere_rosetta/l10n/app_localizations.dart';

ComponentWithType _p(String sym, String py, String hv, String en, String? type, int pos) =>
    ComponentWithType(
      component: Component(
          id: 'cmp_$sym', symbol: sym, pinyin: py, hanViet: hv, englishDef: en, strokeCount: 3),
      componentType: type,
      position: pos,
    );

const _cur = Curation({
  '女': {'hv': 'NỮ', 'vi': 'phụ nữ', 'en': 'woman', 'icon': 'u5973_女.svg'},
  '马': {'hv': 'MÃ', 'vi': 'ngựa', 'en': 'horse', 'icon': 'u9a6c_马.svg'},
  '子': {'hv': 'TỬ', 'vi': 'con', 'en': 'child', 'icon': 'u5b50_子.svg'},
}, {
  '妈': {'马': 'phonetic'}
}, {
  '妈': {'vi': 'vi story', 'en': 'en story'}
}, {
  '氢': {'en': 'hydrogen (H)'},
  '丁': {'en': 'Nail', 'vi': 'Cái đinh', 'hv': 'ĐINH, TRANH', 'py': 'dīng / zhēng'},
});

Widget _host(Widget child, UiLang lang, {Curation cur = _cur}) => ProviderScope(
      overrides: [
        curationProvider.overrideWith((ref) async => cur),
        uiLangProvider.overrideWith(() => _L(lang)),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        locale: lang.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
            body: SizedBox(width: 360, child: Padding(padding: const EdgeInsets.all(16), child: child))),
      ),
    );

class _L extends UiLangNotifier {
  final UiLang l;
  _L(this.l);
  @override
  UiLang build() => l;
}

void main() {
  test('Curation precedence', () {
    expect(_cur.hanViet('女', 'NỮA'), 'NỮ');
    expect(_cur.hanViet('山', 'SƠN'), 'SƠN'); // falls back to DB
    expect(_cur.meaning('马', UiLang.vi, 'horse; surname'), 'ngựa');
    expect(_cur.meaning('山', UiLang.en, 'mountain; hill'), 'mountain');
    expect(_cur.partType('妈', '马'), 'phonetic');
    expect(_cur.partType('妈', '女'), isNull);
    expect(_cur.story('妈', UiLang.en), 'en story');
    expect(_cur.iconAsset('马'), 'assets/component_icons/u9a6c_马.svg');
    expect(_cur.iconAsset('山'), isNull);
    expect(_cur.englishDef('氢', 'ammonia'), 'hydrogen (H)');
    expect(_cur.englishDef('山', 'mountain'), 'mountain'); // falls back to DB
    expect(_cur.englishDef('丁', 'x', UiLang.vi), 'Cái đinh');
    expect(_cur.englishDef('氢', 'x', UiLang.vi), 'hydrogen (H)'); // no VI -> curated EN
    expect(_cur.hanViet('丁', 'ĐINH'), 'ĐINH, TRANH');
    // Stories-level definition also drives the component tile caption.
    expect(_cur.meaning('丁', UiLang.vi, 'x'), 'Cái đinh');
    expect(_cur.meaning('丁', UiLang.en, 'x'), 'Nail');
    expect(_cur.meaning('氢', UiLang.vi, 'x'), 'hydrogen (H)'); // no VI -> curated EN
    expect(_cur.pinyin('丁', 'dīng'), 'dīng / zhēng');
    expect(_cur.pinyin('山', 'shān'), 'shān');
    expect(_cur.symbolsByPinyin('zheng'), ['丁']);
    expect(_cur.symbolsByPinyin('zhēng'), ['丁']);
    expect(_cur.symbolsByPinyin('ding'), ['丁']);
    expect(_cur.symbolsByPinyin('z'), isEmpty);
  });

  for (final lang in UiLang.values) {
    testWidgets('strip renders (${lang.name}) and tile tap fires', (tester) async {
      String? tapped;
      await tester.pumpWidget(_host(
        ComponentTree(
          charSymbol: '妈', charPinyin: 'mā', decomposition: '⿰女马',
          components: [
            _p('女', 'nǚ', '', 'woman', 'semantic', 0),
            _p('马', 'mǎ', '', 'horse', 'semantic', 1), // override → phonetic
          ],
          onComponentTap: (s) => tapped = s,
        ),
        lang,
      ));
      await tester.pumpAndSettle();
      expect(find.text(lang == UiLang.vi ? 'Âm' : 'Sound'), findsOneWidget);
      expect(find.text(lang == UiLang.vi ? 'Nghĩa' : 'Meaning'), findsOneWidget);
      expect(find.text(lang == UiLang.vi ? 'ngựa' : 'horse'), findsOneWidget);
      expect(find.text('MÃ'), lang == UiLang.vi ? findsOneWidget : findsNothing);
      await tester.tap(find.text('马 mǎ'));
      expect(tapped, '马');
    }, skip: true); // pictograph strip paused (see component_tree.dart)
  }

  testWidgets('no icons -> legacy text rows', (tester) async {
    await tester.pumpWidget(_host(
      ComponentTree(
        charSymbol: '情', charPinyin: 'qíng', decomposition: '⿰忄青',
        components: [_p('忄', 'xīn', 'TÂM', 'heart', 'semantic', 0)],
      ),
      UiLang.vi,
      cur: Curation.empty,
    ));
    await tester.pumpAndSettle();
    expect(find.text('忄'), findsOneWidget);
    expect(find.text('+'), findsNothing);
  });
}
