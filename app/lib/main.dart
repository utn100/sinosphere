import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/database/database.dart';
import 'core/services/compound_curation_service.dart';
import 'core/services/database_provider.dart';
import 'core/services/lang_mode_provider.dart';
import 'core/services/ui_lang_provider.dart';
import 'core/services/notification_service.dart'
    show notificationContainer, scheduleWordOfDay, initNotifications;
import 'features/coach_mark/coach_mark_service.dart'
    show CoachMarkNotifier, GraphCoachMarkNotifier;
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // web: /c/月 instead of /#/c/月 (no-op on Android)

  // Native only: on the web this maps to the Screen Orientation API, which can leave the
  // future pending (startup stalled before the database opened), and tablets should rotate.
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  final prefsFuture = SharedPreferences.getInstance();
  final dbFuture    = openDatabase(); // native splash covers this

  final prefs = await prefsFuture;
  final storedLang  = prefs.getString('sinosphere_lang_mode');
  final storedTheme = prefs.getString('sinosphere_theme_mode');
  if (storedLang == 'korean')  LangModeNotifier.cached = LangMode.korean;
  if (storedTheme == 'dark')   ThemeModeNotifier.cached = ThemeMode.dark;
  if (storedTheme == 'light')  ThemeModeNotifier.cached = ThemeMode.light;
  if (storedTheme == 'system') ThemeModeNotifier.cached = ThemeMode.system;
  UiLangNotifier.cached = UiLangNotifier.resolve(prefs.getString(kUiLangKey));
  UiLangChosenNotifier.cached = prefs.containsKey(kUiLangKey);
  CoachMarkNotifier.cached       = prefs.getBool('sinosphere_coach_mark_done')    ?? false;
  GraphCoachMarkNotifier.cached  = prefs.getBool('sinosphere_graph_coach_done')   ?? false;

  final sw = Stopwatch()..start();
  final db = await dbFuture;
  final tDb = sw.elapsedMilliseconds;
  final applied = await applyCompoundCuration(db, prefs); // one-time per curation file version
  if (kIsWeb) print('[sinosphere] startup: db ${tDb}ms, curation $applied words ${sw.elapsedMilliseconds - tDb}ms');
  hideStartupLoader(); // web: remove the #loader overlay
  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  notificationContainer = container;

  runApp(UncontrolledProviderScope(
    container: container,
    child: const SinosphereApp(),
  ));

  // Initialize notifications early (idempotent) so a cold-start tap — launching
  // the app from the daily-word notification — has its payload retrieved via
  // getNotificationAppLaunchDetails() inside initNotifications() and replayed
  // into pendingNotifWordProvider. Done right after runApp (container is set)
  // rather than waiting for the delayed scheduleWordOfDay below, so the word
  // sheet shows without the ~1s lag. Fire-and-forget: never blocks first frame.
  if (!kIsWeb) initNotifications(); // local notifications are Android-only

  // Wait for activity to fully attach before requesting notification permission.
  // addPostFrameCallback alone is not enough in release builds — onAttachedToActivity
  // fires asynchronously and mainActivity may still be null on first frame.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!kIsWeb) scheduleWordOfDay(container);
  });
}
