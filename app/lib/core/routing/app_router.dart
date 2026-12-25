import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/dict_card/dict_card_provider.dart';
import '../../features/graph/graph_provider.dart' show graphProvider;
import '../../features/onboarding/language_picker_screen.dart';
import '../../features/shell/app_shell.dart';
import '../services/lang_mode_provider.dart';
import '../services/char_of_day.dart';

/// Web only: real URLs for the app's state, so links can be shared and the browser's
/// Back/Forward walk your lookups. Android keeps a plain MaterialApp (see app.dart).
///
///   /c/月            character card (ZH)          /graph/月    graph (ZH)
///   /w/从今以后       compound word card (ZH)       /reader  /decks
///   /kr  /kr/s/<id>  KR card (Sino-Korean word)   /kr/n/<id>   KR native word
///   /kr/graph  /kr/reader  /kr/decks
///   /am/nhật         every character read NHẬT (Hán-Việt sound browser)
///
/// The URL is derived from providers (tab, active character, open word, language mode);
/// each change becomes a browser history entry. Opening a URL sets those providers.

/// Compound word whose card is open (sheet or side panel), for the URL. Set by
/// `showAdaptiveSheet(routeWord: …)`.
class OpenWordNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? w) => state = w;
}
final openWordProvider = NotifierProvider<OpenWordNotifier, String?>(OpenWordNotifier.new);

/// Hán-Việt sound whose character list is open (upper case, e.g. 'NHẬT'), for the URL.
/// Set by `showAdaptiveSheet(routeSound: …)`.
class OpenSoundNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? s) => state = s;
}
final openSoundProvider = NotifierProvider<OpenSoundNotifier, String?>(OpenSoundNotifier.new);

/// Full shareable link for an app path (web), e.g. https://…/w/从今以后.
String appLink(Uri path) {
  final b = Uri.base;
  return Uri(
    scheme: b.scheme, host: b.host, port: b.hasPort ? b.port : null,
    pathSegments: path.pathSegments,
  ).toString();
}

/// Link to a character card, word card, or Hán-Việt sound list.
String linkForCharacter(String symbol) => appLink(AppLocation(symbol: symbol).toUri());
String linkForWord(String word) => appLink(AppLocation(word: word).toUri());
String linkForSound(String sound) => appLink(AppLocation(sound: sound).toUri());

@immutable
class AppLocation {
  final bool korean;
  final int tab; // 0 Dict, 1 Graph, 2 Reader, 3 Decks
  final String? symbol; // ZH character
  final String? word; // ZH compound with its card open
  final String? krWord; // 's:<id>' Sino-Korean / 'n:<id>' native
  final String? sound; // Hán-Việt sound list open, upper case ('NHẬT')
  const AppLocation(
      {this.korean = false, this.tab = 0, this.symbol, this.word, this.krWord, this.sound});

  /// '/' with nothing to apply.
  static const root = AppLocation(tab: -1);
  bool get isRoot => tab < 0;

  static AppLocation parse(Uri uri) {
    final seg = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (seg.isEmpty) return root;
    final korean = seg.first == 'kr';
    final s = korean ? seg.sublist(1) : seg;
    String? arg(int i) => s.length > i && s[i].isNotEmpty ? s[i] : null;
    switch (s.isEmpty ? '' : s.first) {
      case 'graph':
        return AppLocation(korean: korean, tab: 1, symbol: korean ? null : arg(1));
      case 'reader':
        return AppLocation(korean: korean, tab: 2);
      case 'decks':
        return AppLocation(korean: korean, tab: 3);
      case 'c' when !korean:
        return AppLocation(symbol: arg(1));
      case 'am' when !korean:
        final a = arg(1);
        return AppLocation(sound: a?.toUpperCase());
      case 'w' when !korean:
        final w = arg(1);
        if (w != null && w.characters.length == 1) return AppLocation(symbol: w);
        return AppLocation(word: w);
      case 's' when korean:
        return AppLocation(korean: true, krWord: arg(1) == null ? null : 's:${arg(1)}');
      case 'n' when korean:
        return AppLocation(korean: true, krWord: arg(1) == null ? null : 'n:${arg(1)}');
      default:
        return AppLocation(korean: korean);
    }
  }

  Uri toUri() {
    final p = korean ? <String>['kr'] : <String>[];
    switch (tab) {
      case 1:
        p.add('graph');
        if (!korean && symbol != null) p.add(symbol!);
      case 2:
        p.add('reader');
      case 3:
        p.add('decks');
      default:
        if (korean) {
          if (krWord != null) p.addAll(krWord!.split(':'));
        } else if (word != null) {
          p.addAll(['w', word!]);
        } else if (sound != null) {
          p.addAll(['am', sound!.toLowerCase()]);
        } else if (symbol != null) {
          p.addAll(['c', symbol!]);
        }
    }
    return Uri(pathSegments: p.isEmpty ? [''] : p);
  }

  /// Short page title ("从今以后 · Sinosphere").
  String? get label => tab == 0 || tab == 1 ? (word ?? sound ?? symbol) : null;
}

class AppRouteParser extends RouteInformationParser<AppLocation> {
  @override
  Future<AppLocation> parseRouteInformation(RouteInformation info) async =>
      AppLocation.parse(info.uri);

  @override
  RouteInformation? restoreRouteInformation(AppLocation configuration) =>
      configuration.isRoot ? null : RouteInformation(uri: configuration.toUri());
}

class AppRouterDelegate extends RouterDelegate<AppLocation>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppLocation> {
  final ProviderContainer container;
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final List<ProviderSubscription<Object?>> _subs = [];
  bool _rootHandled = false;

  AppRouterDelegate(this.container) {
    void changed(Object? _, Object? _) => notifyListeners();
    _subs.addAll([
      container.listen(tabIndexProvider, changed),
      container.listen(activeSymbolProvider, changed),
      container.listen(openWordProvider, changed),
      container.listen(openSoundProvider, changed),
      container.listen(langModeProvider, changed),
      container.listen(activeKrWordProvider, changed),
    ]);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.close();
    }
    super.dispose();
  }

  @override
  AppLocation get currentConfiguration {
    final korean = container.read(langModeProvider) == LangMode.korean;
    final kr = container.read(activeKrWordProvider);
    return AppLocation(
      korean: korean,
      tab: container.read(tabIndexProvider),
      symbol: korean ? null : container.read(activeSymbolProvider),
      word: korean ? null : container.read(openWordProvider),
      sound: korean ? null : container.read(openSoundProvider),
      krWord: korean && kr != null ? '${kr.isNativeKorean ? 'n' : 's'}:${kr.id}' : null,
    );
  }

  @override
  Future<void> setNewRoutePath(AppLocation loc) async {
    if (loc.isRoot) {
      // Opening the bare site: start on the character of the day (once per page load).
      if (_rootHandled) return;
      _rootHandled = true;
      final daily = await container.read(charOfDayProvider.future);
      if (daily != null && container.read(langModeProvider) == LangMode.chinese) {
        container.read(activeSymbolProvider.notifier).set(daily);
        await container.read(graphProvider.notifier).setFocal(daily);
      }
      return;
    }
    _rootHandled = true;
    final current = currentConfiguration;
    if (loc.korean != current.korean) {
      await container.read(langModeProvider.notifier)
          .set(loc.korean ? LangMode.korean : LangMode.chinese);
    }
    if (loc.symbol != null && loc.symbol != current.symbol) {
      container.read(activeSymbolProvider.notifier).set(loc.symbol!);
      if (loc.tab == 1) await container.read(graphProvider.notifier).setFocal(loc.symbol!);
    }
    container.read(tabIndexProvider.notifier).set(loc.tab);

    // Going back to a location without an open word closes whatever is on top of the shell
    // (word sheet / side panel, pushed pages).
    if ((loc.word == null && current.word != null) ||
        (loc.sound == null && current.sound != null)) {
      navigatorKey.currentState?.popUntil((r) => r.isFirst);
      container.read(openWordProvider.notifier).set(null);
      container.read(openSoundProvider.notifier).set(null);
    }
    final pending = loc.word != null && loc.word != current.word
        ? 'zh|${loc.word}'
        : loc.sound != null && loc.sound != current.sound
        ? 'am|${loc.sound}'
        : loc.krWord != null && loc.krWord != current.krWord
            ? '${loc.krWord!.startsWith('n:') ? 'krn' : 'krs'}|${loc.krWord!.substring(2)}'
            : null;
    if (pending != null) container.read(pendingNotifWordProvider.notifier).set(pending);
  }

  @override
  Widget build(BuildContext context) {
    final label = currentConfiguration.label;
    return Title(
      title: label == null ? 'Sinosphere' : '$label · Sinosphere',
      color: Theme.of(context).colorScheme.primary,
      child: Navigator(
        key: navigatorKey,
        pages: const [MaterialPage(child: LanguageGate(child: AppShell()))],
        onDidRemovePage: (_) {},
      ),
    );
  }
}
