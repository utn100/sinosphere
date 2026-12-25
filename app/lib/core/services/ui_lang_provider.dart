import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../l10n/app_localizations.dart';

/// App (UI + curated content) language. Separate from [LangMode] (ZH/KR content mode).
enum UiLang { vi, en }

const kUiLangKey = 'sinosphere_ui_lang';

class UiLangNotifier extends Notifier<UiLang> {
  // Pre-seeded in main.dart before the first frame (same pattern as ThemeModeNotifier).
  static UiLang cached = UiLang.vi;

  /// Stored choice wins; otherwise follow the device locale (vi → vi, else en).
  static UiLang resolve(String? stored) {
    if (stored == 'vi') return UiLang.vi;
    if (stored == 'en') return UiLang.en;
    return ui.PlatformDispatcher.instance.locale.languageCode == 'vi'
        ? UiLang.vi
        : UiLang.en;
  }

  @override
  UiLang build() => cached;

  /// Persists the choice and marks the first-launch picker as done.
  Future<void> set(UiLang lang) async {
    cached = lang;
    state = lang;
    UiLangChosenNotifier.cached = true;
    ref.read(uiLangChosenProvider.notifier).markChosen();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kUiLangKey, lang.name);
  }
}

/// True once the user has picked a language (stored key exists). While false,
/// the first-launch language picker is shown instead of the app.
class UiLangChosenNotifier extends Notifier<bool> {
  static bool cached = false; // seeded in main.dart from prefs

  @override
  bool build() => cached;
  void markChosen() => state = true;
}

final uiLangChosenProvider =
    NotifierProvider<UiLangChosenNotifier, bool>(UiLangChosenNotifier.new);

/// Offline suggestion for the first-launch picker (no IP lookup, no network):
/// device language `vi` → Vietnamese; else a Vietnam time zone or a VN region
/// code → Vietnamese; else English.
UiLang suggestUiLang({String? timezone}) {
  final loc = ui.PlatformDispatcher.instance.locale;
  if (loc.languageCode == 'vi') return UiLang.vi;
  if (timezone == 'Asia/Ho_Chi_Minh' || timezone == 'Asia/Saigon') return UiLang.vi;
  if (loc.countryCode == 'VN') return UiLang.vi;
  return UiLang.en;
}

final uiLangProvider = NotifierProvider<UiLangNotifier, UiLang>(UiLangNotifier.new);

extension UiLangX on UiLang {
  Locale get locale => Locale(name);
}

/// Localizations for code with no BuildContext (services, providers). NOT reactive:
/// it reads the language at call time, so use `AppLocalizations.of(context)` in widgets.
AppLocalizations currentL10n() => lookupAppLocalizations(UiLangNotifier.cached.locale);
