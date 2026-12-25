import '../../core/services/tts_service.dart';
import '../../core/widgets/speak_button.dart';
import '../../core/services/compound_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart' show TargetPosition;
import 'package:vector_math/vector_math_64.dart' show Vector3;
import '../../core/database/database.dart';
import '../../core/services/database_provider.dart';
import '../../core/services/lang_mode_provider.dart';
import '../../core/theme/app_theme.dart';
import '../coach_mark/coach_mark_service.dart'
    show graphCoachMarkProvider, graphCoachSearchKey, graphCoachRadicalKey,
         graphCoachCanvasKey, showGraphCoachMarkTour;
import '../dict_card/dict_card_provider.dart';
import '../dict_card/widgets/word_enrichment.dart';
import '../dict_card/widgets/bookmark_button.dart';
import '../practice/practice_screen.dart';
import '../shell/app_shell.dart' show tabIndexProvider;
import '../../core/widgets/layout_mode.dart';
import '../search/search_bar.dart';
import 'graph_provider.dart';
import 'graph_painter.dart';
import 'korean_graph_view.dart';
import 'models/graph_data.dart';
import 'models/graph_node.dart';
import 'widgets/graph_legend.dart';
import '../../l10n/app_localizations.dart';
import '../../core/services/ui_lang_provider.dart';
import '../../core/widgets/web_selectable.dart';
import '../../core/widgets/adaptive_sheet.dart';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/platform/download.dart';

class GraphScreen extends ConsumerStatefulWidget {
  const GraphScreen({super.key});

  @override
  ConsumerState<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends ConsumerState<GraphScreen> {
  String? _selectedId;
  bool    _radicalBarVisible = true;
  String  _activeRadical = '土';
  String  _activePinyin  = 'tǔ';
  final Map<String, CompoundWord> _wordCache = {};
  final _transformCtrl = TransformationController();

  /// Desktop two-pane: the last symbol this graph pushed to the character card. The graph
  /// follows card changes made elsewhere (search, card links) but not its own.
  String? _ownSymbol;
  bool _hoverNode = false;
  void _setCard(String s) {
    _ownSymbol = s;
    ref.read(activeSymbolProvider.notifier).set(s);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _centerGraph();
      final symbol = ref.read(activeSymbolProvider);
      await ref.read(graphProvider.notifier).setFocal(symbol);
      // Init radical pill with the initial focal character's pinyin
      final ch = await ref.read(databaseProvider).characterDao.getBySymbol(symbol);
      if (mounted) {
        setState(() {
          _activeRadical = symbol;
          _activePinyin  = ch?.pinyin ?? '';
        });
      }
    });
  }

  Future<void> _maybeShowGraphTour() async {
    if (!mounted) return;
    // Desktop two-pane hides the graph's own search bar the tour starts with.
    if (LayoutScope.read(context) == LayoutMode.expanded) return;
    final done = ref.read(graphCoachMarkProvider);
    if (done) return;

    // Wait for setFocal to populate the graph (poll up to 2 s)
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      if (ref.read(graphProvider).nodes.isNotEmpty) break;
    }
    if (!mounted) return;

    // Load compound words onto the focal node so the compound step is non-empty.
    // Only expand if no compound nodes exist yet (expandFocalCompounds toggles).
    final graph = ref.read(graphProvider);
    final focalNode = graph.nodes.where((n) => n.type == GraphNodeType.focal).firstOrNull;
    final hasCompounds = graph.nodes.any((n) => n.type == GraphNodeType.compound);
    if (focalNode != null && !hasCompounds && graph.focalSymbol.length == 1) {
      final db = ref.read(databaseProvider);
      final char = await db.characterDao.getBySymbol(graph.focalSymbol);
      if (!mounted) return;
      if (char != null) {
        await ref
            .read(graphProvider.notifier)
            .expandFocalCompounds(char.id, focalNode.id, graph.focalSymbol);
        if (!mounted) return;
      }
    }

    // Expand the first component so sibling nodes are present for the tour.
    // Siblings only appear after expandComponent — they aren't in the initial setFocal state.
    final graphAfterCompounds = ref.read(graphProvider);
    final firstComp = graphAfterCompounds.nodes
        .where((n) => n.type == GraphNodeType.component && !n.isExpanded)
        .firstOrNull;
    final hasSiblings = graphAfterCompounds.nodes.any((n) => n.type == GraphNodeType.sibling);
    if (firstComp != null && !hasSiblings) {
      final compDbId    = firstComp.id.replaceFirst('comp:', '');
      final parentNodeId = firstComp.parentId ?? '';
      final charDbId    = parentNodeId.contains(':') ? parentNodeId.split(':').last : '';
      if (charDbId.isNotEmpty) {
        await ref.read(graphProvider.notifier).expandComponent(compDbId, charDbId);
        if (!mounted) return;
      }
    }

    // Re-fit now that compound nodes are in the graph and canvas has repainted
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    _fitGraphToViewport();

    // One more frame for the viewport transform to settle before computing
    // screen-space coordinates for each node target
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;

    final nodeTargets = _buildNodeTourTargets();
    showGraphCoachMarkTour(
      context: context,
      ref: ref,
      nodeTargets: nodeTargets,
    );
  }

  /// Converts a canvas-space [Offset] to screen-space using the current
  /// InteractiveViewer transform and the canvas viewport's screen position.
  Offset? _nodeToScreen(Offset canvasPos) {
    final canvasBox = graphCoachCanvasKey.currentContext
        ?.findRenderObject() as RenderBox?;
    if (canvasBox == null) return null;
    // Relative to the Navigator, matching how the coach-mark package places keyTargets
    // (correct inside the centred wide-screen column too).
    final navigator = graphCoachCanvasKey.currentContext
        ?.findAncestorStateOfType<NavigatorState>()?.context.findRenderObject();
    final viewportOrigin = canvasBox.localToGlobal(Offset.zero, ancestor: navigator);

    final matrix = _transformCtrl.value;
    final vec = matrix.transform3(Vector3(canvasPos.dx, canvasPos.dy, 0));
    return viewportOrigin + Offset(vec.x, vec.y);
  }

  /// Builds [TargetPosition]s for one node of each type present in the graph,
  /// in traversal order: focal → component → sibling → compound.
  List<({GraphNodeType type, TargetPosition pos})> _buildNodeTourTargets() {
    final nodes = ref.read(graphProvider).nodes;
    final results = <({GraphNodeType type, TargetPosition pos})>[];

    for (final type in const [
      GraphNodeType.focal,
      GraphNodeType.component,
      GraphNodeType.sibling,
      GraphNodeType.compound,
    ]) {
      final node = nodes.where((n) => n.type == type).firstOrNull;
      if (node == null) continue;
      final screen = _nodeToScreen(node.position);
      if (screen == null) continue;
      final diameter = node.radius * 2 + 16;
      results.add((
        type: type,
        pos: TargetPosition(
          Size(diameter, diameter),
          screen - Offset(diameter / 2, diameter / 2),
        ),
      ));
    }
    return results;
  }

  /// Desktop two-pane only: size of the canvas area. The graph is then fitted to it instead
  /// of centring the 800×800 canvas on the whole screen (the phone behaviour, unchanged).
  Size? _canvasSize;

  /// Size of the canvas area on every layout (the graph below the header bars).
  Size? _canvasArea;

  /// Phone / tablet: after a new focal, fit once when its own compound words arrive (they
  /// sit on the outer ring and would start off-screen at 1:1).
  String? _fitWhenWordsFor;

  void _scheduleFit({double padding = 40}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitGraphToViewport(padding: padding);
    });
  }

  void _centerGraph() {
    if (_canvasSize != null) return _scheduleFit();
    final size = context.size;
    if (size == null) return;
    const canvasSize = 800.0;
    final dx = (size.width  - canvasSize) / 2;
    final dy = (size.height - canvasSize) / 2;
    _transformCtrl.value = Matrix4.translationValues(dx, dy, 0);
  }

  /// Fit all current graph nodes into the viewport with padding.
  /// The focal node is anchored near the upper-centre; the translation is
  /// then clamped so the full bounding box stays within the padded viewport.
  void _fitGraphToViewport({double padding = 60.0}) {
    final size = _canvasArea ?? context.size;
    if (size == null) return;
    final nodes = ref.read(graphProvider).visible().nodes;
    if (nodes.isEmpty) return;

    // Bounding box in canvas space
    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;
    for (final n in nodes) {
      final r = n.radius;
      if (n.position.dx - r < minX) minX = n.position.dx - r;
      if (n.position.dy - r < minY) minY = n.position.dy - r;
      if (n.position.dx + r > maxX) maxX = n.position.dx + r;
      if (n.position.dy + r > maxY) maxY = n.position.dy + r;
    }

    final contentW = maxX - minX;
    final contentH = maxY - minY;
    if (contentW <= 0 || contentH <= 0) return;

    final availW = size.width  - padding * 2;
    final availH = size.height - padding * 2;
    final scaleX = availW / contentW;
    final scaleY = availH / contentH;
    // Tablets / desktop have room to zoom in past 1:1 so labels are easier to read.
    final maxFit = MediaQuery.sizeOf(context).shortestSide >= 600 ? 1.35 : 1.0;
    final scale  = (scaleX < scaleY ? scaleX : scaleY).clamp(0.3, maxFit);

    // Anchor focal node at horizontal centre, 35 % from top of available area.
    final focal = nodes.where((n) => n.type == GraphNodeType.focal).firstOrNull;
    final focalCanvas = focal?.position ?? Offset((minX + maxX) / 2, (minY + maxY) / 2);
    var tx = size.width  / 2 - focalCanvas.dx * scale;
    var ty = padding + availH * 0.35 - focalCanvas.dy * scale;

    // Clamp so the full bounding box stays inside the padded viewport.
    // Left/top: bbox scaled left/top edge must be >= padding.
    tx = tx.clamp(padding - minX * scale, double.infinity);
    ty = ty.clamp(padding - minY * scale, double.infinity);
    // Right/bottom: bbox scaled right/bottom edge must be <= size - padding.
    tx = tx.clamp(double.negativeInfinity, size.width  - padding - maxX * scale);
    ty = ty.clamp(double.negativeInfinity, size.height - padding - maxY * scale);

    final m = Matrix4.diagonal3Values(scale, scale, 1.0);
    m.setTranslationRaw(tx, ty, 0);
    _transformCtrl.value = m;
  }

  @override
  void dispose() {
    _transformCtrl.dispose();
    super.dispose();
  }

  Future<void> _onNodeTap(GraphNode node) async {
    setState(() => _selectedId = node.id);
    _maybeShowTapTip();

    final notifier = ref.read(graphProvider.notifier);
    final db = ref.read(databaseProvider);

    switch (node.type) {
      case GraphNodeType.focal:
        final focalSymbol = ref.read(graphProvider).focalSymbol;
        if (focalSymbol.length == 1) {
          // Something else is open: close it and show the focal's own words instead.
          if (await notifier.showFocalWords()) {
            if (!mounted) break;
            setState(() => _selectedId = null);
            if (LayoutScope.isExpanded(context)) _setCard(focalSymbol); // card back to the focal
            break;
          }
          // Single character — open dict card
          _setCard(focalSymbol);
          ref.read(tabIndexProvider.notifier).set(0);
        } else {
          // Compound word — show bottom sheet as before
          CompoundWord? cw = _wordCache[node.id];
          if (cw == null) {
            cw = await db.compoundDao.getBySimplified(focalSymbol);
            if (cw != null) _wordCache[node.id] = cw;
          }
          if (cw != null && mounted) _showRelatedSheet(cw);
        }

      case GraphNodeType.root:
        // Root radical tap — reload (collapse expanded children)
        await notifier.setFocal(ref.read(graphProvider).focalSymbol);
        setState(() => _selectedId = null);

      case GraphNodeType.component:
        final compId = node.id.replaceFirst('comp:', '');
        if (LayoutScope.isExpanded(context)) _setCard(node.label); // card beside the graph
        // H6: look up the parent character from the node's parentId, not focalSymbol
        // parentId is 'focal:${char.id}' or 'sib:${char.id}'
        final parentNodeId = node.parentId ?? '';
        final charDbId = parentNodeId.contains(':')
            ? parentNodeId.split(':').last
            : '';
        if (charDbId.isNotEmpty) {
          if (ref.read(graphProvider).soundAnchor != null) {
            await notifier.toggleSoundFamily(); // back to the full graph
          }
          await notifier.expandComponent(compId, charDbId);
        }

      case GraphNodeType.sibling:
        final charId = node.id.replaceFirst('sib:', '');
        if (LayoutScope.isExpanded(context)) _setCard(node.label); // card beside the graph
        await notifier.expandSibling(charId, node.id, node.label);

      case GraphNodeType.compound:
        CompoundWord? cw = _wordCache[node.id];
        if (cw == null) {
          cw = await db.compoundDao.getBySimplified(node.label);
          if (cw != null) _wordCache[node.id] = cw;
        }
        if (cw != null && mounted) {
          _showRelatedSheet(cw);
        }

      case GraphNodeType.sound:
        // Same as a sibling: tap loads this character's compound words
        final charId = node.id.replaceFirst('snd:', '');
        if (LayoutScope.isExpanded(context)) _setCard(node.label);
        await notifier.expandSibling(charId, node.id, node.label);

      case GraphNodeType.showMore:
        if (node.parentId != null) {
          // Strip either 'sib:' or 'focal:' prefix to get the raw DB character id
          final charId = node.parentId!
              .replaceFirst('sib:', '')
              .replaceFirst('snd:', '')
              .replaceFirst('focal:', '');
          final parentNode = ref.read(graphProvider).nodes
              .firstWhere((n) => n.id == node.parentId, orElse: () => node);
          if (node.label == '−') {
            notifier.removeLastCompoundPage(charId, node.parentId!);
          } else {
            await notifier.loadMoreCompounds(charId, node.parentId!, parentNode.label);
          }
        }
    }
  }

  static const _graphTipKey    = 'sinosphere_graph_tip_shown';
  static const _graphTapTipKey = 'sinosphere_graph_tap_tip_shown';

  Future<void> _maybeShowTapTip() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_graphTapTipKey) ?? false) return;
    await prefs.setBool(_graphTapTipKey, true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).graphTapNodeTip),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _toggleSoundFamily() async {
    final ok = await ref.read(graphProvider.notifier).toggleSoundFamily();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context).graphNothingSoundsLike),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    // Zoom out so the new outer ring is fully visible
    if (ref.read(graphProvider).soundAnchor != null) _fitGraphToViewport();
  }

  Future<void> _onNodeLongPress(GraphNode node) async {
    if (node.type != GraphNodeType.sibling &&
        node.type != GraphNodeType.sound &&
        node.type != GraphNodeType.component) return;
    _setCard(node.label);
    ref.read(tabIndexProvider.notifier).set(0);
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_graphTipKey) ?? false)) {
      await prefs.setBool(_graphTipKey, true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context).graphLongPressTip),
          duration: const Duration(seconds: 3),
        ));
      }
    }
  }

  void _showRelatedSheet(CompoundWord word) {    showAdaptiveSheet(
      routeWord: word.simplified,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => AdaptiveScrollSheet(
        initialChildSize: 0.5, minChildSize: 0.3, maxChildSize: 0.9,
        expand: false,
        builder: (_, ctrl) => _GraphWordSheet(
          word: word,
          scrollController: ctrl,
          onCharTap: (ch) {
            Navigator.pop(ctx);
            ref.read(activeSymbolProvider.notifier).set(ch);
            ref.read(tabIndexProvider.notifier).set(0);
          },
        ),
      ),
    );
  }

  GraphNode? _hitTest(Offset tapPos, List<GraphNode> nodes) {
    for (final node in nodes.reversed) {
      if ((tapPos - node.position).distance <= node.radius + 10) return node;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c        = context.colors;
    final graph    = ref.watch(graphProvider);
    final shown    = graph.visible(); // hides siblings while 'Sounds like' is on
    final langMode = ref.watch(langModeProvider);
    final isKorean = langMode == LangMode.korean;
    final known    = ref.watch(knownSymbolsProvider).value ?? const <String>{};

    // Reset radical pill whenever focal symbol changes (e.g. navigating from dict card or collections)
    ref.listen(graphProvider, (prev, next) async {
      if (_canvasSize != null &&
          (next.nodes.length != prev?.nodes.length || next.focalSymbol != prev?.focalSymbol)) {
        _scheduleFit(); // desktop: keep the whole constellation in view as it grows
      }
      if (_canvasSize == null) {
        // New focal, or the first fill of the graph (it starts as an empty 晨).
        if (next.focalSymbol != prev?.focalSymbol || (prev?.nodes.isEmpty ?? true)) {
          _fitWhenWordsFor = next.focalSymbol;
        }
        bool hasFocalWords(GraphData? g) => g != null && g.nodes.any((n) =>
            n.type == GraphNodeType.compound && (n.parentId ?? '').startsWith('focal:'));
        if (_fitWhenWordsFor == next.focalSymbol && hasFocalWords(next) && !hasFocalWords(prev)) {
          _fitWhenWordsFor = null;
          _scheduleFit(padding: 16);
        }
      }
      if (next.focalSymbol.isNotEmpty && next.focalSymbol != prev?.focalSymbol) {
        final ch = await ref.read(databaseProvider).characterDao
            .getBySymbol(next.focalSymbol);
        if (mounted) setState(() {
          _activeRadical = next.focalSymbol;
          _activePinyin  = ch?.pinyin ?? '';
        });
      }
    });

    // Desktop two-pane: follow the character card when it changes from the card side.
    final expanded = LayoutScope.of(context) == LayoutMode.expanded;
    ref.listen<String>(activeSymbolProvider, (prev, next) async {
      if (!expanded) return;
      if (next == _ownSymbol) return;
      _ownSymbol = null;
      if (next.isEmpty || next == ref.read(graphProvider).focalSymbol) return;
      setState(() => _selectedId = null);
      await ref.read(graphProvider.notifier).setFocal(next);
      if (mounted) _centerGraph();
    });

    // Fire Graph coach mark the first time the user navigates to this tab
    ref.listen(tabIndexProvider, (prev, next) {
      if (next == 1 && prev != 1) {
        ref.invalidate(knownSymbolsProvider); // refresh constellation glow
        _maybeShowGraphTour();
      }
    });

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: isKorean
            ? const KoreanGraphView()
            : Column(children: [
          // Search bar (desktop: the character card beside the graph has the search)
          if (!expanded) Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SinosphereSearchBar(
              key: graphCoachSearchKey,
              onResultSelected: (result) async {
                if (result.simplified.length == 1) {
                  ref.read(activeSymbolProvider.notifier).set(result.simplified);
                  await ref.read(graphProvider.notifier).setFocal(result.simplified);
                } else {
                  await ref.read(graphProvider.notifier).setFocalWord(
                    result.simplified,
                    result.simplified.split(''),
                  );
                }
                _centerGraph();
              },
            ),
          ),
          const SizedBox(height: 8),

          // Legend row + radical collapse pill
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              const Align(alignment: Alignment.centerLeft, child: GraphLegend()),
              const Spacer(),
              // Active-radical pill — tap to show/hide radical picker
              GestureDetector(
                onTap: () => setState(() => _radicalBarVisible = !_radicalBarVisible),
                child: Container(
                  key: graphCoachRadicalKey,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.hanviet.withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.hanviet.withAlpha(80)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(_activeRadical,
                        style: const TextStyle(color: AppTheme.hanviet,
                            fontSize: 13, fontWeight: FontWeight.w800)),
                    if (_activePinyin.isNotEmpty) ...[
                      const Text(' · ', style: TextStyle(color: AppTheme.hanviet, fontSize: 11)),
                      Text(_activePinyin,
                          style: const TextStyle(color: AppTheme.hanviet,
                              fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                    const SizedBox(width: 4),
                    Icon(
                      _radicalBarVisible ? Icons.expand_less : Icons.expand_more,
                      color: AppTheme.hanviet, size: 16),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 6),

          // Sound-family toggle + reading summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SoundFamilyBar(
              graph: graph,
              onToggle: _toggleSoundFamily,
            ),
          ),
          const SizedBox(height: 6),

          // Radical picker bar — collapsible
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _radicalBarVisible
                ? _RadicalBar(onTap: (radical) async {
                    _setCard(radical);
                    await ref.read(graphProvider.notifier).setFocal(radical);
                    // Look up pinyin for the pill label
                    final ch = await ref.read(databaseProvider)
                        .characterDao.getBySymbol(radical);
                    setState(() {
                      _selectedId = null;
                      _activeRadical = radical;
                      _activePinyin  = ch?.pinyin ?? '';
                    });
                    _centerGraph();
                  })
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 6),

          // Canvas
          Expanded(
            key: graphCoachCanvasKey,
            child: graph.nodes.isEmpty
                ? Center(child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppTheme.hanviet))
                : LayoutBuilder(builder: (context, box) {
                    _canvasArea = box.biggest;
                    if (expanded) {
                      final sz = box.biggest;
                      if (sz != _canvasSize) {
                        _canvasSize = sz;
                        _scheduleFit();
                      }
                    } else {
                      _canvasSize = null;
                    }
                    final viewer = InteractiveViewer(
                    constrained: false,
                    transformationController: _transformCtrl,
                    minScale: 0.3,
                    maxScale: 3.0,
                    child: MouseRegion(
                      // Pointer cursor over nodes (desktop / web).
                      cursor: _hoverNode ? SystemMouseCursors.click : MouseCursor.defer,
                      onHover: (e) {
                        final over = _hitTest(e.localPosition, shown.nodes) != null;
                        if (over != _hoverNode) setState(() => _hoverNode = over);
                      },
                      child: GestureDetector(
                      onTapUp: (details) {
                        final node = _hitTest(details.localPosition, shown.nodes);
                        if (node != null) _onNodeTap(node);
                      },
                      onLongPressStart: (details) {
                        final node = _hitTest(details.localPosition, shown.nodes);
                        if (node != null) _onNodeLongPress(node);
                      },
                      child: SizedBox(
                        width: 800,
                        height: 800,
                        child: CustomPaint(
                          painter: GraphPainter(shown,
                              selectedId: _selectedId,
                              knownSymbols: known),
                          size: const Size(800, 800),
                        ),
                      ),
                    ),
                    ),
                  );
                    if (!kIsWeb || !canDownloadFiles) return viewer;
                    return Stack(children: [
                      Positioned.fill(child: viewer),
                      Positioned(
                        right: 12,
                        bottom: 8,
                        child: IconButton.filledTonal(
                          tooltip: AppLocalizations.of(context).graphSaveImage,
                          icon: const Icon(Icons.download, size: 18),
                          onPressed: () => _saveGraphImage(shown, known),
                        ),
                      ),
                    ]);
                  }),
          ),

          // Hint bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              AppLocalizations.of(context).graphHintBar,
              style: TextStyle(color: c.textMuted, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ),
        ]),  // Column
      ),    // SafeArea
    );
  }
}

// ── Graph image export (web) ──────────────────────────────────────────────────
extension on _GraphScreenState {
  /// Renders the whole graph (not just the visible part) to a PNG with a caption and
  /// downloads it, e.g. "sinosphere-日.png".
  Future<void> _saveGraphImage(GraphData shown, Set<String> known) async {
    if (shown.nodes.isEmpty) return;
    final c = context.colors;
    var bounds = Rect.fromCircle(center: shown.nodes.first.position, radius: 1);
    for (final n in shown.nodes) {
      // Labels sit under the node, so leave more room below.
      bounds = bounds.expandToInclude(Rect.fromLTRB(n.position.dx - n.radius - 40,
          n.position.dy - n.radius - 24, n.position.dx + n.radius + 40,
          n.position.dy + n.radius + 44));
    }
    const minW = 560.0, footerH = 56.0, scale = 2.0;
    if (bounds.width < minW) {
      final dx = (minW - bounds.width) / 2;
      bounds = Rect.fromLTRB(bounds.left - dx, bounds.top, bounds.right + dx, bounds.bottom);
    }
    final w = bounds.width, h = bounds.height + footerH;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = c.bg);
    canvas.save();
    canvas.translate(-bounds.left, -bounds.top);
    GraphPainter(shown, knownSymbols: known).paint(canvas, const Size(800, 800));
    canvas.restore();

    final focal = shown.nodes.firstWhere(
        (n) => n.type == GraphNodeType.focal || n.parentId == null,
        orElse: () => shown.nodes.first);
    final font = Theme.of(context).textTheme.bodyMedium?.fontFamily;
    final title = TextPainter(
      text: TextSpan(style: TextStyle(fontFamily: font), children: [
        TextSpan(text: focal.label,
            style: TextStyle(color: c.text, fontSize: 22, fontWeight: FontWeight.w800)),
        if (focal.subLabel != null)
          TextSpan(text: '  ${focal.subLabel}',
              style: const TextStyle(color: AppTheme.hanviet, fontSize: 15,
                  fontWeight: FontWeight.w800, letterSpacing: 1)),
      ]),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w / 2);
    final brand = TextPainter(
      text: TextSpan(text: 'Sinosphere · ${Uri.base.host}',
          style: TextStyle(fontFamily: font, color: c.textMuted, fontSize: 12,
              fontWeight: FontWeight.w600)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: w - title.width - 60);
    final y = bounds.height + (footerH - title.height) / 2;
    title.paint(canvas, Offset(20, y));
    brand.paint(canvas, Offset(w - brand.width - 20, y + (title.height - brand.height) / 2));

    final image = await recorder.endRecording()
        .toImage((w * scale).ceil(), (h * scale).ceil());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (png == null) return;
    await downloadBytes(png.buffer.asUint8List(), 'sinosphere-${focal.label}.png', 'image/png');
  }
}

// ── Sound-family toggle ───────────────────────────────────────────────────────
/// "Sounds like" pill. When active, summarises the matches, e.g.
/// "qíng · 5 same sound".
class _SoundFamilyBar extends StatelessWidget {
  final GraphData graph;
  final VoidCallback onToggle;
  const _SoundFamilyBar({required this.graph, required this.onToggle});

  String _summary() {
    final count =
        graph.nodes.where((n) => n.type == GraphNodeType.sound).length;
    return currentL10n().graphSoundSummary(graph.soundAnchor ?? '', count);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = graph.soundAnchor != null;
    const color = AppTheme.soundAlike;
    return Row(children: [
      GestureDetector(
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withAlpha(active ? 46 : 20),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha(active ? 200 : 80)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.graphic_eq, size: 14, color: color),
            const SizedBox(width: 5),
            Text(AppLocalizations.of(context).graphSoundsLike,
                style: const TextStyle(color: color, fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
      if (active) ...[
        const SizedBox(width: 10),
        Expanded(
          child: Text(_summary(),
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.textMuted, fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ),
      ] else
        const Spacer(),
    ]);
  }
}

// ── Radical picker panel ──────────────────────────────────────────────────────
class _RadicalBar extends ConsumerStatefulWidget {
  final void Function(String radical) onTap;
  const _RadicalBar({required this.onTap});

  @override
  ConsumerState<_RadicalBar> createState() => _RadicalBarState();
}

class _RadicalBarState extends ConsumerState<_RadicalBar> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radicals = ref.watch(topRadicalsProvider);

    return radicals.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (all) {
        final shown = _expanded ? all : all.take(30).toList();
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border, width: 0.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Header row
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(children: [
                Text(AppLocalizations.of(context).graphSelectRadical,
                    style: TextStyle(color: c.textMuted, fontSize: 9,
                        fontWeight: FontWeight.w800, letterSpacing: 1)),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.hanviet.withAlpha(26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(_expanded
                        ? AppLocalizations.of(context).graphCollapse
                        : AppLocalizations.of(context).graphShowAll(all.length),
                        style: const TextStyle(color: AppTheme.hanviet,
                            fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ),
            // Radical grid — scrollable when expanded
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: _expanded ? 220 : 120),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Wrap(
                  spacing: 6, runSpacing: 6,
                  children: shown.map((r) => _RadicalChip(
                    radical: r,
                    onTap: () => widget.onTap(r),
                  )).toList(),
                ),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _RadicalChip extends ConsumerWidget {
  final String radical;
  final VoidCallback onTap;
  const _RadicalChip({required this.radical, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    // Try to get HV from the characters table via the provider state
    final graph = ref.watch(graphProvider);   // M2: watch so highlight updates
    final isFocal = graph.focalSymbol == radical;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46, height: 52,
        decoration: BoxDecoration(
          color: isFocal
              ? AppTheme.sky.withAlpha(51)
              : AppTheme.hanviet.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isFocal ? AppTheme.sky : AppTheme.hanviet.withAlpha(38),
            width: isFocal ? 1.5 : 0.5,
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(radical, style: TextStyle(color: c.text, fontSize: 18,
              fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

// ── Graph word detail sheet ───────────────────────────────────────────────────
class _GraphWordSheet extends StatelessWidget {
  final CompoundWord word;
  final ScrollController scrollController;
  final void Function(String ch) onCharTap;

  const _GraphWordSheet({
    required this.word, required this.scrollController, required this.onCharTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return WebSelectable(child: ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        // Handle + listen + practice row (same as the other word sheets)
        Row(children: [
          const Spacer(),
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(2))),
          const Spacer(),
          SpeakButton(text: word.simplified, lang: SpeakLang.zh),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => PracticeScreen(
                symbol: word.simplified, pinyin: word.pinyin,
                hanViet: word.hanViet, englishDef: word.englishDef,
                wordId: word.id,
              ),
            )),
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(Icons.edit_outlined, color: c.textMuted, size: 24),
            ),
          ),
        ]),
        const SizedBox(height: 20),
        Wrap(
          spacing: 4, runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: word.simplified.split('').map((ch) => GestureDetector(
            onTap: () => onCharTap(ch),
            onLongPress: () => copyToClipboard(context, word.simplified),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8), color: Colors.transparent),
              child: Text(ch, style: TextStyle(
                  color: c.text, fontSize: 48, fontWeight: FontWeight.w700, height: 1.1)),
            ),
          )).toList(),
        ),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic, children: [
          Flexible(child: Text(word.hanViet,
              style: const TextStyle(color: AppTheme.hanviet, fontSize: 20,
                  fontWeight: FontWeight.w900, letterSpacing: 1),
              softWrap: true)),
          const SizedBox(width: 12),
          Flexible(child: Text(word.pinyin,
              style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 14))),
        ]),
        const SizedBox(height: 8),
        CompoundDef(word, style: TextStyle(color: c.text, fontSize: 14, height: 1.5)),
        if (word.hskLevel != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppTheme.hanviet.withAlpha(38),
                borderRadius: BorderRadius.circular(8)),
            child: Text('HSK ${word.hskLevel == 7 ? '7-9' : word.hskLevel}',
                style: const TextStyle(color: AppTheme.hanviet, fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ),
        ],
        const SizedBox(height: 10),
        BookmarkButton(wordId: word.id),
        WordEnrichmentSection(
          wordId:          word.id,
          simplified:      word.simplified,
          pinyin:          word.pinyin,
          englishDef:      word.englishDef,
          initialSynonyms: word.synonyms,
          initialAntonyms: word.antonyms,
          initialExample:  word.exampleSentence,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: c.surf, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border, width: 0.5)),
          child: Row(children: [
            Icon(Icons.touch_app_outlined, size: 14, color: c.textMuted),
            const SizedBox(width: 8),
            Expanded(child: Text(AppLocalizations.of(context).graphTapAnyChar,
                style: TextStyle(color: c.textMuted, fontSize: 11))),
          ]),
        ),
      ],
    ));
  }
}
