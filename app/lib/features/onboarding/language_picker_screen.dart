import 'package:flutter/material.dart';
import '../../core/widgets/readable_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import '../../core/services/ui_lang_provider.dart';
import '../../core/theme/app_theme.dart';

/// Shows the first-launch language picker until the user has chosen a language,
/// then the app. Existing installs without a stored choice see it once.
class LanguageGate extends ConsumerWidget {
  final Widget child;
  const LanguageGate({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(uiLangChosenProvider);
    return chosen ? child : const ReadableColumn(maxWidth: 720, child: LanguagePickerScreen());
  }
}

class LanguagePickerScreen extends ConsumerStatefulWidget {
  const LanguagePickerScreen({super.key});

  @override
  ConsumerState<LanguagePickerScreen> createState() => _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends ConsumerState<LanguagePickerScreen> {
  UiLang _suggested = suggestUiLang();

  @override
  void initState() {
    super.initState();
    _refineWithTimezone();
  }

  Future<void> _refineWithTimezone() async {
    try {
      final tz = await FlutterTimezone.getLocalTimezone(); // String in v4.x
      if (!mounted) return;
      setState(() => _suggested = suggestUiLang(timezone: tz));
    } catch (_) {/* keep the locale-based suggestion */}
  }

  @override
  Widget build(BuildContext context) {
    // Bilingual on purpose: nothing is chosen yet, so no ARB language applies.
    final c = context.colors;
    final notifier = ref.read(uiLangProvider.notifier);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(children: [
            const Spacer(flex: 2),
            const Text('字',
                style: TextStyle(color: AppTheme.coral, fontSize: 64, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text('Chọn ngôn ngữ',
                style: TextStyle(color: c.text, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Choose your language',
                style: TextStyle(color: c.textSub, fontSize: 16, fontWeight: FontWeight.w600)),
            const Spacer(),
            _LangCard(
              title: 'Tiếng Việt',
              subtitle: 'Nghĩa, mẹo nhớ và giao diện bằng tiếng Việt',
              badge: _suggested == UiLang.vi ? 'Gợi ý · Suggested' : null,
              highlighted: _suggested == UiLang.vi,
              onTap: () => notifier.set(UiLang.vi),
            ),
            const SizedBox(height: 14),
            _LangCard(
              title: 'English',
              subtitle: 'Meanings, memory tricks and interface in English',
              badge: _suggested == UiLang.en ? 'Suggested · Gợi ý' : null,
              highlighted: _suggested == UiLang.en,
              onTap: () => notifier.set(UiLang.en),
            ),
            const SizedBox(height: 20),
            Text('Có thể đổi sau trong Cài đặt · You can change this later in Settings',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textMuted, fontSize: 12)),
            const Spacer(flex: 2),
          ]),
        ),
      ),
    );
  }
}

class _LangCard extends StatelessWidget {
  final String title, subtitle;
  final String? badge;
  final bool highlighted;
  final VoidCallback onTap;
  const _LangCard({
    required this.title, required this.subtitle, required this.highlighted,
    required this.onTap, this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: highlighted ? AppTheme.hanviet.withAlpha(26) : c.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: highlighted ? AppTheme.hanviet : c.border,
              width: highlighted ? 1.5 : 0.5),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: TextStyle(color: c.text, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: c.textSub, fontSize: 12.5)),
              if (badge != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppTheme.hanviet.withAlpha(51),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(badge!,
                      style: const TextStyle(color: AppTheme.hanviet, fontSize: 10,
                          fontWeight: FontWeight.w800)),
                ),
              ],
            ]),
          ),
          Icon(Icons.arrow_forward_ios, size: 16, color: c.textMuted),
        ]),
      ),
    );
  }
}
