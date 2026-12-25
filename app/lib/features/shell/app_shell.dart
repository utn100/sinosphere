import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/lang_mode_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/layout_mode.dart';
import '../../l10n/app_localizations.dart';
import '../coach_mark/coach_mark_service.dart'
    show coachModePillKey, coachSettingsGearKey, coachGraphNavKey, coachMarkProvider, showCoachMarkTour;
import '../dict_card/dict_card_screen.dart';
import '../collections/collections_screen.dart';
import '../graph/graph_screen.dart';
import '../reader/reader_screen.dart';
import '../settings/settings_screen.dart';
import 'tab_index_provider.dart';

export 'tab_index_provider.dart' show tabIndexProvider;

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    // Show coach mark tour on first launch, after the first frame so all
    // GlobalKeys are attached (search bar, mode pill, component row).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shown = ref.read(coachMarkProvider);
      if (!shown) {
        showCoachMarkTour(context: context, ref: ref);
      }
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// "/" (when not typing in a field) or ⌘K / Ctrl+K: jump to the dictionary search.
  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || !mounted) return false;
    final kb = HardwareKeyboard.instance;
    final cmdK = e.logicalKey == LogicalKeyboardKey.keyK &&
        (kb.isMetaPressed || kb.isControlPressed);
    final slash = e.character == '/' && !kb.isMetaPressed && !kb.isControlPressed &&
        !kb.isAltPressed;
    if (!cmdK && !slash) return false;
    if (slash) {
      final focusCtx = FocusManager.instance.primaryFocus?.context;
      if (focusCtx != null &&
          (focusCtx.widget is EditableText ||
              focusCtx.findAncestorWidgetOfExactType<EditableText>() != null)) {
        return false; // typing a "/" into a text field
      }
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
    ref.read(tabIndexProvider.notifier).set(0);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => dictSearchFocusRequests.value++)
      ..scheduleFrame();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = ref.watch(tabIndexProvider);
    final langMode = ref.watch(langModeProvider);
    final isKorean = langMode == LangMode.korean;
    final t = AppLocalizations.of(context);

    final mode = LayoutScope.of(context);
    if (mode != LayoutMode.compact) {
      return _WideShell(tabIndex: tabIndex, langMode: langMode, expanded: mode == LayoutMode.expanded);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackPress != null &&
            now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastBackPress = now;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.shellBackToExit),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'SINOSPHERE',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
            color: isKorean ? const Color(0xFF818CF8) : AppTheme.coral,
          ),
        ),
        actions: [
          IconButton(
            key: coachSettingsGearKey,
            icon: Icon(Icons.tune,
                color: isKorean ? const Color(0xFF818CF8) : AppTheme.coral,
                size: 20),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
            padding: const EdgeInsets.only(right: 4),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _LangModePill(key: coachModePillKey, langMode: langMode),
          ),
        ],
      ),
      body: IndexedStack(
        index: tabIndex,
        children: const [
          DictCardScreen(),
          GraphScreen(),
          ReaderScreen(),
          CollectionsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        key: coachGraphNavKey,
        selectedIndex: tabIndex,
        onDestinationSelected: (i) => ref.read(tabIndexProvider.notifier).set(i),
        destinations: [
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: t.shellTabDict),
          NavigationDestination(icon: Icon(Icons.hub_outlined),       selectedIcon: Icon(Icons.hub),       label: t.shellTabGraph),
          NavigationDestination(icon: Icon(Icons.article_outlined),   selectedIcon: Icon(Icons.article),   label: t.shellTabReader),
          NavigationDestination(icon: Icon(Icons.layers_outlined),    selectedIcon: Icon(Icons.layers),    label: t.shellTabDecks),
        ],
      ),
    ), // Scaffold
    ); // PopScope
  }
}

class _LangModePill extends ConsumerWidget {
  final LangMode langMode;
  final Axis direction;
  const _LangModePill({super.key, required this.langMode, this.direction = Axis.horizontal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKorean = langMode == LangMode.korean;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Flex(
        direction: direction,
        mainAxisSize: MainAxisSize.min,
        children: [
          _PillButton(
            label: 'ZH',
            active: !isKorean,
            activeColor: AppTheme.coral,
            onTap: () => ref.read(langModeProvider.notifier).set(LangMode.chinese),
          ),
          _PillButton(
            label: 'KR',
            active: isKorean,
            activeColor: const Color(0xFF818CF8),
            onTap: () => ref.read(langModeProvider.notifier).set(LangMode.korean),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _PillButton({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            fontFamily: 'monospace',
            letterSpacing: 0.5,
            color: active ? activeColor : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}


/// Tablet / desktop shell: navigation rail on the left instead of the top bar + bottom bar.
///
/// [expanded] (desktop) merges Dict and Graph into one "Explore" workspace: the graph and the
/// character card side by side, kept in sync through activeSymbolProvider. Tab indexes stay
/// 0–3 everywhere else in the app (0 = Dict, 1 = Graph, 2 = Reader, 3 = Decks); here 0 and 1
/// both show Explore, so every existing `tabIndexProvider.set(...)` keeps working.
class _WideShell extends ConsumerWidget {
  final int tabIndex;
  final LangMode langMode;
  final bool expanded;
  const _WideShell({required this.tabIndex, required this.langMode, required this.expanded});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final isKorean = langMode == LangMode.korean;
    final accent = isKorean ? const Color(0xFF818CF8) : AppTheme.coral;
    final theme = Theme.of(context);

    // Rail slot <-> tab index.
    final railIndex = expanded ? (tabIndex <= 1 ? 0 : tabIndex - 1) : tabIndex;
    void select(int i) {
      final tab = expanded ? (i == 0 ? (tabIndex <= 1 ? tabIndex : 0) : i + 1) : i;
      ref.read(tabIndexProvider.notifier).set(tab);
    }

    NavigationRailDestination dest(IconData icon, IconData selected, String label) =>
        NavigationRailDestination(
          icon: Tooltip(message: label, child: Icon(icon)),
          selectedIcon: Icon(selected),
          label: Text(label),
        );

    final destinations = [
      if (expanded)
        dest(Icons.explore_outlined, Icons.explore, t.shellTabExplore)
      else ...[
        dest(Icons.menu_book_outlined, Icons.menu_book, t.shellTabDict),
        dest(Icons.hub_outlined, Icons.hub, t.shellTabGraph),
      ],
      dest(Icons.article_outlined, Icons.article, t.shellTabReader),
      dest(Icons.layers_outlined, Icons.layers, t.shellTabDecks),
    ];

    final rail = Column(children: [
      const SizedBox(height: 14),
      Text('SINO\nSPHERE',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, height: 1.2, fontWeight: FontWeight.w800,
              letterSpacing: 1.6, color: accent)),
      Expanded(
        child: NavigationRail(
          key: coachGraphNavKey,
          backgroundColor: theme.scaffoldBackgroundColor,
          selectedIndex: railIndex,
          onDestinationSelected: select,
          labelType: NavigationRailLabelType.all,
          minWidth: WideLayoutRail.width,
          groupAlignment: -0.85,
          destinations: destinations,
        ),
      ),
      Tooltip(
        message: t.settingsTitle,
        child: IconButton(
          key: coachSettingsGearKey,
          icon: Icon(Icons.tune, color: accent, size: 22),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
      ),
      const SizedBox(height: 8),
      _LangModePill(key: coachModePillKey, langMode: langMode, direction: Axis.vertical),
      const SizedBox(height: 16),
    ]);

    final pages = expanded
        ? const [_ExploreWorkspace(), ReaderScreen(), CollectionsScreen()]
        : const [DictCardScreen(), GraphScreen(), ReaderScreen(), CollectionsScreen()];

    return Scaffold(
      body: Row(children: [
        SizedBox(width: WideLayoutRail.width, child: rail),
        const VerticalDivider(width: 1),
        Expanded(child: IndexedStack(index: railIndex, children: pages)),
      ]),
    );
  }
}

/// Rail width, shared with WideLayout's column sizing.
abstract final class WideLayoutRail {
  static const width = 96.0;
}

/// Desktop "Explore": graph (flexible) + character card (fixed width) side by side.
class _ExploreWorkspace extends StatelessWidget {
  const _ExploreWorkspace();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      // Card ~40% of the space, within a readable range.
      final cardW = (box.maxWidth * 0.4).clamp(420.0, 620.0);
      return Row(children: [
        const Expanded(child: GraphScreen()),
        const VerticalDivider(width: 1),
        SizedBox(width: cardW, child: const DictCardScreen()),
      ]);
    });
  }
}
