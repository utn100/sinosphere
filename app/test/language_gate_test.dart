import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinosphere_rosetta/core/services/ui_lang_provider.dart';
import 'package:sinosphere_rosetta/features/onboarding/language_picker_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    UiLangChosenNotifier.cached = false;
    UiLangNotifier.cached = UiLang.vi;
  });

  Widget host() => const ProviderScope(
        child: MaterialApp(home: LanguageGate(child: Text('APP'))),
      );

  testWidgets('shows picker until a language is chosen, then the app', (tester) async {
    await tester.pumpWidget(host());
    await tester.pump();
    expect(find.text('Chọn ngôn ngữ'), findsOneWidget);
    expect(find.text('APP'), findsNothing);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('APP'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString(kUiLangKey), 'en');
  });

  testWidgets('already-chosen install skips the picker', (tester) async {
    UiLangChosenNotifier.cached = true;
    await tester.pumpWidget(host());
    expect(find.text('APP'), findsOneWidget);
  });

  test('suggestion follows a Vietnam time zone', () {
    expect(suggestUiLang(timezone: 'Asia/Ho_Chi_Minh'), UiLang.vi);
  });
}
