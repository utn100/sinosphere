import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../graph/models/graph_node.dart' show GraphNodeType;
import '../shell/tab_index_provider.dart' show tabIndexProvider;
import '../../core/widgets/layout_mode.dart';

const _kCoachMarkDone      = 'sinosphere_coach_mark_done';
const _kGraphCoachMarkDone = 'sinosphere_graph_coach_done';

// ── Global keys — attached to target widgets ──────────────────────────────────

/// Search bar on the Dict card screen.
final coachSearchBarKey = GlobalKey(debugLabel: 'coachSearchBar');

/// ZH/KR mode pill in the app bar.
final coachModePillKey = GlobalKey(debugLabel: 'coachModePill');

/// Settings gear icon button in the app bar.
final coachSettingsGearKey = GlobalKey(debugLabel: 'coachSettingsGear');

/// First component row in the STRUCTURAL DECOMPOSITION card.
final coachComponentRowKey = GlobalKey(debugLabel: 'coachComponentRow');

/// Bookmark button on the character hero card.
final coachBookmarkKey = GlobalKey(debugLabel: 'coachBookmark');

/// Navigation bar (used to point at the Graph tab destination).
final coachGraphNavKey = GlobalKey(debugLabel: 'coachGraphNav');

/// Search bar inside the Graph screen.
final graphCoachSearchKey = GlobalKey(debugLabel: 'graphCoachSearch');

/// Radical pill inside the Graph screen.
final graphCoachRadicalKey = GlobalKey(debugLabel: 'graphCoachRadical');

/// Graph canvas area inside the Graph screen.
final graphCoachCanvasKey = GlobalKey(debugLabel: 'graphCoachCanvas');

// ── Provider ──────────────────────────────────────────────────────────────────

class CoachMarkNotifier extends Notifier<bool> {
  static bool cached = false;

  @override
  bool build() => cached;

  Future<void> markShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCoachMarkDone, true);
    cached = true;
    state = true;
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCoachMarkDone, false);
    cached = false;
    state = false;
  }
}

final coachMarkProvider =
    NotifierProvider<CoachMarkNotifier, bool>(CoachMarkNotifier.new);

// ── Helpers ───────────────────────────────────────────────────────────────────

/// Returns a [TargetPosition] over the Graph tab icon (index 1 of 4) in the
/// navigation bar, derived from [coachGraphNavKey]'s render box at call time.
TargetPosition _graphTabPosition(BuildContext context) {
  final RenderBox? navBox =
      coachGraphNavKey.currentContext?.findRenderObject() as RenderBox?;
  if (navBox == null) {
    // Fallback: bottom-centre of screen
    final s = MediaQuery.of(context).size;
    return TargetPosition(const Size(72, 56), Offset(s.width / 2 - 36, s.height - 72));
  }
  // Relative to the Navigator (as the coach-mark package does for keyTargets), so it stays
  // correct when the app is drawn in a centred column on wide screens (see WideLayout).
  final navigator = coachGraphNavKey.currentContext
      ?.findAncestorStateOfType<NavigatorState>()?.context.findRenderObject();
  final navOffset = navBox.localToGlobal(Offset.zero, ancestor: navigator);
  final navSize   = navBox.size;
  // 4 equal-width slots; Graph is slot index 1
  final slotWidth = navSize.width / 4;
  final tabLeft   = navOffset.dx + slotWidth * 1;
  return TargetPosition(
    Size(slotWidth, navSize.height),
    Offset(tabLeft, navOffset.dy),
  );
}

// ── Graph tab first-visit coach mark ─────────────────────────────────────────

class GraphCoachMarkNotifier extends Notifier<bool> {
  static bool cached = false;

  @override
  bool build() => cached;

  Future<void> markShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kGraphCoachMarkDone, true);
    cached = true;
    state = true;
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kGraphCoachMarkDone, false);
    cached = false;
    state = false;
  }
}

final graphCoachMarkProvider =
    NotifierProvider<GraphCoachMarkNotifier, bool>(GraphCoachMarkNotifier.new);

// ── Tour builder ──────────────────────────────────────────────────────────────

List<TargetFocus> buildCoachTargets(BuildContext context) {
  final t = AppLocalizations.of(context);
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final labelColor = isDark ? Colors.white : Colors.black87;

  return [
    TargetFocus(
      identify: 'search_bar',
      keyTarget: coachSearchBarKey,
      shape: ShapeLightFocus.RRect,
      radius: 16,
      paddingFocus: 6,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          child: _CoachCard(
            icon: Icons.search,
            color: AppTheme.coral,
            title: t.coachSearchTitle,
            body: t.coachSearchBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
    TargetFocus(
      identify: 'mode_pill',
      keyTarget: coachModePillKey,
      shape: ShapeLightFocus.RRect,
      radius: 12,
      paddingFocus: 8,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          child: _CoachCard(
            icon: Icons.translate,
            color: const Color(0xFF818CF8),
            title: t.coachModeTitle,
            body: t.coachModeBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
    TargetFocus(
      identify: 'settings_gear',
      keyTarget: coachSettingsGearKey,
      shape: ShapeLightFocus.Circle,
      paddingFocus: 10,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          child: _CoachCard(
            icon: Icons.tune,
            color: const Color(0xFF64748B),
            title: t.coachSettingsTitle,
            body: t.coachSettingsBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
    TargetFocus(
      identify: 'bookmark',
      keyTarget: coachBookmarkKey,
      shape: ShapeLightFocus.RRect,
      radius: 14,
      paddingFocus: 8,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          child: _CoachCard(
            icon: Icons.bookmark_border,
            color: AppTheme.hanviet,
            title: t.coachBookmarkTitle,
            body: t.coachBookmarkBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
    TargetFocus(
      identify: 'component_row',
      keyTarget: coachComponentRowKey,
      shape: ShapeLightFocus.RRect,
      radius: 14,
      paddingFocus: 6,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          child: _CoachCard(
            icon: Icons.account_tree_outlined,
            color: AppTheme.semantic,
            title: t.coachComponentTitle,
            body: t.coachComponentBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
    TargetFocus(
      identify: 'graph_nav',
      targetPosition: _graphTabPosition(context),
      shape: ShapeLightFocus.RRect,
      radius: 20,
      paddingFocus: 6,
      enableOverlayTab: false,  // we handle the tap manually via onClickTarget
      contents: [
        TargetContent(
          align: ContentAlign.top,
          child: _CoachCard(
            icon: Icons.hub_outlined,
            color: const Color(0xFF10B981),
            title: t.coachGraphNavTitle,
            body: t.coachGraphNavBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
  ];
}

void showCoachMarkTour({
  required BuildContext context,
  required WidgetRef ref,
}) {
  final targets = buildCoachTargets(context);
  // Keep steps that either have a live keyTarget or use a manual targetPosition
  // The "Graph tab" step points at the phone's bottom bar; tablets/desktop use a rail.
  final compact = LayoutScope.read(context) == LayoutMode.compact;
  final live = targets.where((t) {
    if (t.identify == 'graph_nav') return compact;
    if (t.targetPosition != null) return true;
    final key = t.keyTarget;
    return key != null && key.currentContext != null;
  }).toList();

  if (live.isEmpty) return;

  TutorialCoachMark(
    targets: live,
    colorShadow: Colors.black,
    opacityShadow: 0.75,
    paddingFocus: 6,
    pulseEnable: true,
    hideSkip: false,
    textSkip: AppLocalizations.of(context).coachSkip,
    textStyleSkip: const TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
    ),
    alignSkip: Alignment.bottomLeft,
    onClickTarget: (target) {
      if (target.identify == 'graph_nav') {
        // Navigate to Graph tab; the Graph screen's ref.listen picks up the
        // tab change and fires the Graph tour after a 500 ms delay.
        Future.microtask(() {
          ref.read(coachMarkProvider.notifier).markShown();
          ref.read(tabIndexProvider.notifier).set(1);
        });
      }
    },
    onFinish: () => Future.microtask(
        () => ref.read(coachMarkProvider.notifier).markShown()),
    onSkip: () {
      Future.microtask(() => ref.read(coachMarkProvider.notifier).markShown());
      return true;
    },
  ).show(context: context);
}

// ── Graph tour builder ────────────────────────────────────────────────────────

List<TargetFocus> buildGraphCoachTargets(BuildContext context) {
  final t = AppLocalizations.of(context);
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final labelColor = isDark ? Colors.white : Colors.black87;

  return [
    TargetFocus(
      identify: 'graph_search',
      keyTarget: graphCoachSearchKey,
      shape: ShapeLightFocus.RRect,
      radius: 16,
      paddingFocus: 6,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          child: _CoachCard(
            icon: Icons.search,
            color: const Color(0xFF10B981),
            title: t.coachGraphSearchTitle,
            body: t.coachGraphSearchBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
    TargetFocus(
      identify: 'graph_radical',
      keyTarget: graphCoachRadicalKey,
      shape: ShapeLightFocus.RRect,
      radius: 12,
      paddingFocus: 8,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          child: _CoachCard(
            icon: Icons.category_outlined,
            color: AppTheme.hanviet,
            title: t.coachGraphRadicalTitle,
            body: t.coachGraphRadicalBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
    TargetFocus(
      identify: 'graph_canvas',
      keyTarget: graphCoachCanvasKey,
      shape: ShapeLightFocus.RRect,
      radius: 14,
      paddingFocus: 8,
      enableOverlayTab: true,
      contents: [
        TargetContent(
          align: ContentAlign.top,
          child: _CoachCard(
            icon: Icons.hub_outlined,
            color: AppTheme.coral,
            title: t.coachGraphCanvasTitle,
            body: t.coachGraphCanvasBody,
            labelColor: labelColor,
          ),
        ),
      ],
    ),
  ];
}

void showGraphCoachMarkTour({
  required BuildContext context,
  required WidgetRef ref,
  List<({GraphNodeType type, TargetPosition pos})> nodeTargets = const [],
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final labelColor = isDark ? Colors.white : Colors.black87;

  final targets = buildGraphCoachTargets(context);
  final live = targets.where((t) {
    final key = t.keyTarget;
    return key != null && key.currentContext != null;
  }).toList();

  // Append one step per node type, in traversal order
  final screenH = MediaQuery.of(context).size.height;
  for (final nt in nodeTargets) {
    final meta = _nodeTypeMeta(nt.type, isDark, AppLocalizations.of(context));
    if (meta == null) continue;
    // Place the card below the node when the node is in the upper half of the
    // screen, above when it's in the lower half, so the card stays visible.
    final nodeCentreY = nt.pos.offset.dy + nt.pos.size.height / 2;
    final align = nodeCentreY < screenH / 2 ? ContentAlign.bottom : ContentAlign.top;
    live.add(TargetFocus(
      identify: 'node_${nt.type.name}',
      targetPosition: nt.pos,
      shape: ShapeLightFocus.Circle,
      paddingFocus: 10,
      enableOverlayTab: false,
      contents: [
        TargetContent(
          align: align,
          child: _CoachCard(
            icon: meta.icon,
            color: meta.color,
            title: meta.title,
            body: meta.body,
            labelColor: labelColor,
          ),
        ),
      ],
    ));
  }

  if (live.isEmpty) return;

  TutorialCoachMark(
    targets: live,
    colorShadow: Colors.black,
    opacityShadow: 0.75,
    paddingFocus: 6,
    pulseEnable: true,
    hideSkip: false,
    textSkip: AppLocalizations.of(context).coachSkip,
    textStyleSkip: const TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
    ),
    alignSkip: Alignment.bottomLeft,
    onFinish: () => Future.microtask(
        () => ref.read(graphCoachMarkProvider.notifier).markShown()),
    onSkip: () {
      Future.microtask(
          () => ref.read(graphCoachMarkProvider.notifier).markShown());
      return true;
    },
  ).show(context: context);
}

// ── Node type metadata ────────────────────────────────────────────────────────

typedef _NodeMeta = ({String title, String body, IconData icon, Color color});

_NodeMeta? _nodeTypeMeta(GraphNodeType type, bool isDark, AppLocalizations t) => switch (type) {
  GraphNodeType.focal => (
    title: t.coachNodeFocalTitle,
    body: t.coachNodeFocalBody,
    icon: Icons.center_focus_strong,
    color: AppTheme.coral,
  ),
  GraphNodeType.component => (
    title: t.coachNodeComponentTitle,
    body: t.coachNodeComponentBody,
    icon: Icons.account_tree_outlined,
    color: AppTheme.semantic,
  ),
  GraphNodeType.sibling => (
    title: t.coachNodeSiblingTitle,
    body: t.coachNodeSiblingBody,
    icon: Icons.hub_outlined,
    color: const Color(0xFF10B981),
  ),
  GraphNodeType.compound => (
    title: t.coachNodeCompoundTitle,
    body: t.coachNodeCompoundBody,
    icon: Icons.menu_book_outlined,
    color: AppTheme.hanviet,
  ),
  _ => null,
};

// ── Coach card content widget ─────────────────────────────────────────────────

class _CoachCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final Color labelColor;

  const _CoachCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(230),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).coachTapToContinue,
            style: TextStyle(
              color: Colors.white.withAlpha(180),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
