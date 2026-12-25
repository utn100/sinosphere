import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/routing/app_router.dart';
import 'core/services/ui_lang_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/layout_mode.dart';
import 'core/widgets/readable_column.dart';
import 'l10n/app_localizations.dart';
import 'features/onboarding/language_picker_screen.dart';
import 'features/shell/app_shell.dart';

const _kThemeModeKey = 'sinosphere_theme_mode';

final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static ThemeMode cached = ThemeMode.light;

  @override
  ThemeMode build() => cached;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_kThemeModeKey);
    if (stored == 'dark')   { cached = ThemeMode.dark;   state = ThemeMode.dark;   }
    if (stored == 'light')  { cached = ThemeMode.light;  state = ThemeMode.light;  }
    if (stored == 'system') { cached = ThemeMode.system; state = ThemeMode.system; }
  }

  Future<void> set(ThemeMode m) async {
    cached = m;
    state  = m;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeModeKey, m.name);
  }

  void toggle() => set(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class SinosphereApp extends ConsumerStatefulWidget {
  const SinosphereApp({super.key});

  @override
  ConsumerState<SinosphereApp> createState() => _SinosphereAppState();
}

class _SinosphereAppState extends ConsumerState<SinosphereApp> {
  // Web only: URLs follow the app state (core/routing/app_router.dart).
  AppRouterDelegate? _router;
  final _parser = AppRouteParser();

  @override
  void initState() {
    super.initState();
    if (kIsWeb) _router = AppRouterDelegate(ProviderScope.containerOf(context, listen: false));
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  static const _localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final uiLang    = ref.watch(uiLangProvider);
    final router    = _router;
    if (router != null) {
      return MaterialApp.router(
        title: 'Sinosphere',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        locale: uiLang.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: _localizationsDelegates,
        builder: (context, child) => WideLayout(child: child!),
        routerDelegate: router,
        routeInformationParser: _parser,
      );
    }
    return MaterialApp(
      title: 'Sinosphere',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: uiLang.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: _localizationsDelegates,
      builder: (context, child) => WideLayout(child: child!),
      home: const LanguageGate(child: AppShell()),
    );
  }
}

/// Tablet / desktop (mostly the web app). Decides the [LayoutMode] from the real window and
/// provides it with [LayoutScope]; phones (compact) are unchanged.
///
/// - medium: larger text and a centred, width-capped column (mobile screens + nav rail).
/// - expanded: larger text, full window width; screens lay themselves out in panes.
///
/// MediaQuery is overridden with the column's size, so layout code sees the column, not the
/// window. Coach-mark targets are measured relative to the Navigator, which lives inside it.
class WideLayout extends StatelessWidget {
  final Widget child;
  const WideLayout({super.key, required this.child});

  /// Uses the shorter side, so a phone in landscape (e.g. 844×390) stays at phone size.
  static double scaleFor(Size s) =>
      s.shortestSide < 600 ? 1.0 : (s.width >= 1000 ? 1.25 : 1.15);

  /// Extra column width in medium mode for the navigation rail.
  static const railWidth = WideLayoutRail.width;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final mode = layoutModeFor(mq.size);
    if (mode == LayoutMode.compact) return LayoutScope(mode: mode, child: child);

    final factor = scaleFor(mq.size);
    final scaler = TextScaler.linear(mq.textScaler.scale(14) / 14 * factor);
    if (mode == LayoutMode.expanded) {
      final theme = Theme.of(context);
      final readable = ReadablePageTransitions(theme.pageTransitionsTheme);
      return LayoutScope(
        mode: mode,
        child: MediaQuery(
          data: mq.copyWith(textScaler: scaler),
          // Pushed single-column pages (settings, practice…) get a readable width.
          child: Theme(
            data: theme.copyWith(pageTransitionsTheme: PageTransitionsTheme(builders: {
              for (final p in TargetPlatform.values) p: readable,
            })),
            child: child,
          ),
        ),
      );
    }

    final maxW = 640 * factor + railWidth; // ~816 px on tablets
    final w = mq.size.width < maxW ? mq.size.width : maxW;
    final theme = Theme.of(context);
    return LayoutScope(
      mode: mode,
      child: ColoredBox(
        color: theme.brightness == Brightness.dark
            ? Color.lerp(theme.scaffoldBackgroundColor, Colors.black, 0.25)!
            : Color.lerp(theme.scaffoldBackgroundColor, Colors.black, 0.04)!,
        child: Center(
          child: Container(
            width: w,
            decoration: BoxDecoration(
              border: Border.symmetric(vertical: BorderSide(color: theme.dividerColor.withValues(alpha: 0.4))),
            ),
            child: MediaQuery(
              data: mq.copyWith(size: Size(w, mq.size.height), textScaler: scaler),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
