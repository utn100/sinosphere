import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/ui_lang_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../core/services/notification_service.dart'
    show kNotifEnabled, kNotifHour, kNotifMinute, kNotifOnOpen,
         scheduleWordOfDay, notificationContainer,
         notifDiagnostics, sendTestNotificationNow, scheduleTestInOneMinute;
import '../coach_mark/coach_mark_service.dart'
    show coachMarkProvider, graphCoachMarkProvider, showCoachMarkTour;
import '../shell/app_shell.dart' show tabIndexProvider;

/// Installed app version, e.g. "1.0.2 (3)", read from the platform build info.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

/// Flip to true (and set notifDebugToUi=true in notification_service.dart) to
/// show the notification diagnostic buttons for debugging delivery from an
/// installed release APK. See BUILD_STATUS "Debugging notifications".
const bool _showNotifDiagnostics = false;

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _keyCtrl   = TextEditingController();
  final _urlCtrl   = TextEditingController();
  final _modelCtrl = TextEditingController();
  bool _keyObscured  = true;

  // Notification settings
  bool _notifEnabled = true;
  int  _notifHour    = 15;
  int  _notifMinute  = 0;
  bool _notifOnOpen  = true;
  bool _testing      = false;
  String? _testResult;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await ref.read(aiServiceProvider).loadSettings();
    _keyCtrl.text   = settings.apiKey;
    _urlCtrl.text   = settings.customBaseUrl;
    _modelCtrl.text = settings.customModel;
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() {
      _notifEnabled = prefs.getBool(kNotifEnabled) ?? true;
      _notifHour    = prefs.getInt(kNotifHour)     ?? 15;
      _notifMinute  = prefs.getInt(kNotifMinute)   ?? 0;
      _notifOnOpen  = prefs.getBool(kNotifOnOpen)  ?? true;
    });
  }

  Future<void> _saveNotifPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kNotifEnabled, _notifEnabled);
    await prefs.setInt(kNotifHour,     _notifHour);
    await prefs.setInt(kNotifMinute,   _notifMinute);
    await prefs.setBool(kNotifOnOpen,  _notifOnOpen);
    // Re-arm the OS alarm immediately with the new settings. Without this the
    // change is only picked up on the next cold start. showNow:false so we
    // don't fire an on-open notification just because a setting was tweaked.
    final container = notificationContainer;
    if (container != null) {
      await scheduleWordOfDay(container, showNow: false);
    }
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    _urlCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c        = context.colors;
    final settings = ref.watch(llmSettingsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final t = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        elevation: 0,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: Icon(Icons.arrow_back_ios_new, color: c.text, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: Text(t.settingsTitle,
            style: TextStyle(color: c.text, fontSize: 20,
                fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            // ── LLM Provider ──────────────────────────────────────────
            _SectionHeader(label: t.settingsSectionAiProvider, c: c),
            const SizedBox(height: 8),
            _FreeProviderHint(c: c),
            const SizedBox(height: 12),
            settings.when(
              loading: () => const CircularProgressIndicator(strokeWidth: 2),
              error: (_, _) => const SizedBox.shrink(),
              data: (s) => Column(
                children: [
                  _ProviderPicker(
                    current: s.provider,
                    onChanged: (provider) => _switchProvider(provider),
                  ),
                  const SizedBox(height: 12),
                  // Custom base URL + model (only for custom provider)
                  if (s.provider == LlmProvider.custom) ...[
                    _LabeledField(
                      label: t.settingsBaseUrl,
                      hint: 'https://api.groq.com/openai',
                      controller: _urlCtrl,
                      onChanged: (v) => ref
                          .read(llmSettingsProvider.notifier)
                          .save(s.copyWith(customBaseUrl: v)),
                    ),
                    const SizedBox(height: 8),
                    _LabeledField(
                      label: t.settingsModelName,
                      hint: 'openai/gpt-oss-20b',
                      controller: _modelCtrl,
                      onChanged: (v) => ref
                          .read(llmSettingsProvider.notifier)
                          .save(s.copyWith(customModel: v)),
                    ),
                    const SizedBox(height: 8),
                  ],
                  // API Key
                  _LabeledField(
                    label: s.provider.keyLabel,
                    hint: s.provider.keyHint,
                    controller: _keyCtrl,
                    obscure: _keyObscured,
                    suffixIcon: IconButton(
                      icon: Icon(
                          _keyObscured
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: c.textMuted, size: 18),
                      onPressed: () =>
                          setState(() => _keyObscured = !_keyObscured),
                    ),
                    onChanged: (v) => ref
                        .read(llmSettingsProvider.notifier)
                        .save(s.copyWith(apiKey: v)),
                  ),
                  const SizedBox(height: 8),
                  // Test connection button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.semantic),
                        foregroundColor: AppTheme.semantic,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: _testing
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.semantic))
                          : const Icon(Icons.wifi_tethering, size: 18),
                      label: Text(_testing
                          ? t.settingsTesting
                          : t.settingsTestConnection),
                      onPressed: _testing ? null : () => _testConnection(s),
                    ),
                  ),
                  if (_testResult != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.semantic.withAlpha(26),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SelectableText(_testResult!,
                          style: const TextStyle(
                              color: AppTheme.semantic, fontSize: 12)),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Notifications (not available on web) ─────────────────
            if (!kIsWeb) ...[
            _SectionHeader(label: t.settingsSectionNotifications, c: c),
            const SizedBox(height: 8),
            _SettingsRow(
              c: c,
              label: t.settingsWordOfDay,
              subtitle: t.settingsWordOfDaySubtitle,
              trailing: Switch(
                value: _notifEnabled,
                activeThumbColor: AppTheme.hanviet,
                activeTrackColor: AppTheme.hanviet.withAlpha(77),
                onChanged: (v) { setState(() => _notifEnabled = v); _saveNotifPrefs(); },
              ),
            ),
            if (_notifEnabled) ...[
              const SizedBox(height: 8),
              _SettingsRow(
                c: c,
                label: t.settingsNotifTime,
                subtitle: _timeLabel(t, _notifHour, _notifMinute),
                trailing: Icon(Icons.chevron_right, color: c.textMuted, size: 20),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: _notifHour, minute: _notifMinute),
                    helpText: t.settingsNotifTime,
                  );
                  if (picked != null) {
                    setState(() {
                      _notifHour   = picked.hour;
                      _notifMinute = picked.minute;
                    });
                    _saveNotifPrefs();
                  }
                },
              ),
              const SizedBox(height: 8),
              _SettingsRow(
                c: c,
                label: t.settingsNotifOnOpen,
                subtitle: t.settingsNotifOnOpenSubtitle,
                trailing: Switch(
                  value: _notifOnOpen,
                  activeThumbColor: AppTheme.hanviet,
                  activeTrackColor: AppTheme.hanviet.withAlpha(77),
                  onChanged: (v) { setState(() => _notifOnOpen = v); _saveNotifPrefs(); },
                ),
              ),
              // Notification diagnostics — hidden by default. Enable via
              // _showNotifDiagnostics (see BUILD_STATUS "Debugging notifications").
              if (_showNotifDiagnostics) ...[
              const SizedBox(height: 8),
              _SettingsRow(
                c: c,
                label: 'Send test now',
                subtitle: 'Fire a notification immediately',
                trailing: Icon(Icons.notifications_active_outlined, color: c.textMuted, size: 20),
                onTap: () async {
                  await sendTestNotificationNow();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Test sent — check your notification shade'),
                    ));
                  }
                },
              ),
              const SizedBox(height: 8),
              _SettingsRow(
                c: c,
                label: 'Test in 1 minute',
                subtitle: 'Schedule an exact-alarm test',
                trailing: Icon(Icons.timer_outlined, color: c.textMuted, size: 20),
                onTap: () async {
                  await scheduleTestInOneMinute();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Scheduled — wait ~1 minute (keep phone idle)'),
                    ));
                  }
                },
              ),
              const SizedBox(height: 8),
              _SettingsRow(
                c: c,
                label: 'Diagnostics',
                subtitle: 'Show notification setup state',
                trailing: Icon(Icons.bug_report_outlined, color: c.textMuted, size: 20),
                onTap: () async {
                  final report = await notifDiagnostics();
                  if (!mounted) return;
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Notification diagnostics'),
                      content: Text(report,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close')),
                      ],
                    ),
                  );
                },
              ),
              ],
            ],

            const SizedBox(height: 28),
            ], // !kIsWeb notifications

            // ── Appearance ──────────────────────────────────────────
            _SectionHeader(label: t.settingsSectionAppearance, c: c),
            const SizedBox(height: 8),
            _SettingsRow(
              c: c,
              label: t.settingsLanguage,
              subtitle: t.settingsLanguageSubtitle,
              trailing: _LangToggle(
                value: ref.watch(uiLangProvider),
                onChanged: (l) async {
                  await ref.read(uiLangProvider.notifier).set(l);
                  // Re-arm the daily notification so its stored title/body
                  // follow the newly selected UI language.
                  _saveNotifPrefs();
                },
              ),
            ),
            const SizedBox(height: 8),
            _SettingsRow(
              c: c,
              label: t.settingsDarkMode,
              subtitle: t.settingsDarkModeSubtitle,
              trailing: Switch(
                value: themeMode == ThemeMode.dark,
                activeThumbColor: AppTheme.hanviet,
                activeTrackColor: AppTheme.hanviet.withAlpha(77),
                onChanged: (v) => ref
                    .read(themeModeProvider.notifier)
                    .set(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ),

            const SizedBox(height: 28),

            // ── Actions ──────────────────────────────────────────────
            _SectionHeader(label: t.settingsSectionActions, c: c),
            const SizedBox(height: 8),
            if (!kIsWeb) ...[
            _SettingsRow(
              c: c,
              label: t.settingsRateApp,
              subtitle: t.settingsRateAppSubtitle,
              trailing: Icon(Icons.star_outline, color: c.textMuted, size: 20),
              onTap: _launchRateUrl,
            ),
            const SizedBox(height: 8),
            ],
            _SettingsRow(
              c: c,
              label: t.settingsShareApp,
              subtitle: t.settingsShareAppSubtitle,
              trailing: Icon(Icons.share_outlined, color: c.textMuted, size: 20),
              onTap: _shareApp,
            ),
            const SizedBox(height: 8),
            _SettingsRow(
              c: c,
              label: t.settingsAppGuide,
              subtitle: t.settingsAppGuideSubtitle,
              trailing: Icon(Icons.menu_book_outlined, color: c.textMuted, size: 20),
              onTap: () async {
                await Future.wait([
                  ref.read(coachMarkProvider.notifier).reset(),
                  ref.read(graphCoachMarkProvider.notifier).reset(),
                ]);
                if (!mounted) return;
                ref.read(tabIndexProvider.notifier).set(0);
                Navigator.of(context).pop();
                // Wait for the Settings route to finish popping so the nav bar
                // is fully visible before buildCoachTargets reads its render box.
                await Future.delayed(const Duration(milliseconds: 350));
                if (!mounted) return;
                // ignore: use_build_context_synchronously
                showCoachMarkTour(context: context, ref: ref);
              },
            ),

            const SizedBox(height: 28),

            // ── About ────────────────────────────────────────────────
            _SectionHeader(label: t.settingsSectionAbout, c: c),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border, width: 0.5),
              ),
              child: Column(
                children: [
                  _InfoRow(c: c, label: t.settingsAboutVersion,
                      value: ref.watch(appVersionProvider).value ?? '…'),
                  Divider(height: 16, thickness: 0.5, color: c.border),
                  _InfoRow(c: c, label: 'DB', value: '82 MB'),
                  Divider(height: 16, thickness: 0.5, color: c.border),
                  _InfoRow(c: c, label: t.settingsAboutWords, value: '119,449'),
                  Divider(height: 16, thickness: 0.5, color: c.border),
                  _InfoRow(c: c, label: t.settingsAboutDataSources,
                      value: 'CC-CEDICT · Unihan · Thiều Chửu · MakeMeHanzi'),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  /// Switch provider, persisting the current provider's key first, then
  /// loading the newly-selected provider's own stored key/URL/model into the
  /// fields — so each provider keeps its own credentials.
  Future<void> _switchProvider(LlmProvider provider) async {
    final ai = ref.read(aiServiceProvider);
    // Persist whatever is currently typed under the CURRENT provider.
    final current = ref.read(llmSettingsProvider).value;
    if (current != null) {
      await ai.saveSettings(current.copyWith(
        apiKey: _keyCtrl.text,
        customBaseUrl: current.provider == LlmProvider.custom ? _urlCtrl.text : null,
        customModel:   current.provider == LlmProvider.custom ? _modelCtrl.text : null,
      ));
    }
    // Switch the active provider (leaves every provider's key intact), then
    // reload the NEW provider's own stored credentials into the fields.
    await ai.setActiveProvider(provider);
    final reloaded = await ai.loadSettings();
    if (!mounted) return;
    _keyCtrl.text   = reloaded.apiKey;
    _urlCtrl.text   = reloaded.customBaseUrl;
    _modelCtrl.text = reloaded.customModel;
    setState(() => _testResult = null);
    ref.invalidate(llmSettingsProvider);
  }

  Future<void> _launchRateUrl() async {
    final market = Uri.parse('market://details?id=com.sinosphere.sinosphere_rosetta');
    final web    = Uri.parse('https://play.google.com/store/apps/details?id=com.sinosphere.sinosphere_rosetta');
    if (await canLaunchUrl(market)) {
      await launchUrl(market, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(web, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _shareApp() async {
    await SharePlus.instance.share(
      ShareParams(
        text: currentL10n().settingsShareText(
            'https://play.google.com/store/apps/details?id=com.sinosphere.sinosphere_rosetta'),
      ),
    );
  }

  Future<void> _testConnection(LlmSettings s) async {
    final t = AppLocalizations.of(context);
    setState(() { _testing = true; _testResult = null; });
    final ai     = ref.read(aiServiceProvider);
    String? result;
    String? errorMsg;
    try {
      result = await ai.testConnection(s);
    } catch (e) {
      errorMsg = e.toString();
    }
    setState(() {
      _testing = false;
      if (result != null) {
        _testResult = t.settingsTestOk(result);
      } else if (errorMsg != null) {
        _testResult = t.settingsTestFailedWithError(errorMsg);
      } else {
        _testResult = t.settingsTestFailed;
      }
    });
  }
}

class _ProviderPicker extends StatelessWidget {
  final LlmProvider current;
  final void Function(LlmProvider) onChanged;
  const _ProviderPicker({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.cardBg, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border, width: 0.5),
      ),
      child: RadioGroup<LlmProvider>(
        groupValue: current,
        onChanged: (p) { if (p != null) onChanged(p); },
        child: Column(
        children: LlmProvider.values.map((p) {
          final isLast = p == LlmProvider.values.last;
          return Column(
            children: [
              InkWell(
                onTap: () => onChanged(p),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Radio<LlmProvider>(
                        value: p,
                        fillColor: WidgetStateProperty.resolveWith((s) =>
                            s.contains(WidgetState.selected)
                                ? AppTheme.hanviet
                                : AppTheme.textMuted),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 8),
                      Text(p.displayName,
                          style: TextStyle(
                              color: c.text, fontSize: 14,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(height: 0.5, thickness: 0.5, color: c.border),
            ],
          );
        }).toList(),
      ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final Widget? suffixIcon;
  final void Function(String) onChanged;

  const _LabeledField({
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.suffixIcon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: c.textMuted, fontSize: 11,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          obscureText: obscure,
          onChanged: onChanged,
          style: TextStyle(color: c.text, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint, suffixIcon: suffixIcon),
        ),
      ],
    );
  }
}

class _LangToggle extends StatelessWidget {
  final UiLang value;
  final ValueChanged<UiLang> onChanged;
  const _LangToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget chip(UiLang l, String label) {
      final on = value == l;
      return GestureDetector(
        onTap: () => onChanged(l),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: on ? AppTheme.hanviet.withAlpha(38) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: on ? AppTheme.hanviet : c.border, width: on ? 1 : 0.5),
          ),
          child: Text(label,
              style: TextStyle(
                  color: on ? AppTheme.hanviet : c.textMuted,
                  fontSize: 12, fontWeight: FontWeight.w800)),
        ),
      );
    }

    return Row(mainAxisSize: MainAxisSize.min, children: [
      chip(UiLang.vi, 'VI'),
      const SizedBox(width: 6),
      chip(UiLang.en, 'EN'),
    ]);
  }
}

class _SettingsRow extends StatelessWidget {
  final dynamic c;
  final String label;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  const _SettingsRow({required this.c, required this.label,
      required this.subtitle, required this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: c.cardBg, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: c.text, fontSize: 14,
                    fontWeight: FontWeight.w600)),
                Text(subtitle, style: TextStyle(color: c.textMuted, fontSize: 11)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    ),  // Container
    );  // GestureDetector
  }
}

class _InfoRow extends StatelessWidget {
  final dynamic c;
  final String label;
  final String value;
  const _InfoRow({required this.c, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: c.textMuted, fontSize: 13)),
        Flexible(
          child: Text(value,
              style: TextStyle(color: c.text, fontSize: 12,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final dynamic c;
  const _SectionHeader({required this.label, required this.c});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: TextStyle(
            color: c.textMuted, fontSize: 10,
            fontWeight: FontWeight.w800, letterSpacing: 1));
  }
}

String _timeLabel(AppLocalizations t, int hour, int minute) {
  final h = hour % 12 == 0 ? 12 : hour % 12;
  final ampm = hour < 12 ? t.settingsTimeAm : t.settingsTimePm;
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m $ampm';
}

/// Small info banner pointing users at free ways to power the AI features.
class _FreeProviderHint extends StatelessWidget {
  final dynamic c;
  const _FreeProviderHint({required this.c});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.semantic.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.semantic.withAlpha(60)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome, size: 16, color: AppTheme.semantic),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.settingsFreeAiTitle,
                    style: TextStyle(
                        color: c.text, fontSize: 13,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  t.settingsFreeAiBody,
                  style: TextStyle(
                      color: c.textMuted, fontSize: 11, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
