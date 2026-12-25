import 'dart:math';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database.dart';
import '../../core/services/database_provider.dart';
import 'models/graph_data.dart';
import 'models/graph_node.dart';
import 'models/graph_edge.dart';
import '../../core/services/ui_lang_provider.dart';

const _pageSize = 5;
const _canvasCenter = Offset(400, 400);
const _r1  = 120.0; // components ring
const _r1b = 175.0; // radical children ring (second inner)
const _r2  = 240.0; // siblings ring (after component expansion)
const _r3  = 330.0; // compounds ring
const _rFocalWords = 240.0; // the focal's own compounds (closer: nothing between them and it)
const _spread = pi / 3;

// Top radicals by character count
final topRadicalsProvider = FutureProvider<List<String>>((ref) async {
  final rows = await ref.read(databaseProvider).customSelect('''
    SELECT c.radical FROM characters c
    WHERE c.radical IS NOT NULL AND c.radical != ''
      AND EXISTS (SELECT 1 FROM characters s WHERE s.symbol = c.radical)
    GROUP BY c.radical ORDER BY COUNT(*) DESC LIMIT 214
  ''', readsFrom: {}).get();
  return rows.map((r) => r.read<String>('radical')).toList();
});

/// Characters the user has bookmarked or learned (directly or via a word).
/// Drives the "constellation" glow on graph nodes. Invalidated whenever the
/// Graph tab becomes visible so it reflects the latest bookmarks/memorized.
final knownSymbolsProvider = FutureProvider.autoDispose<Set<String>>(
  (ref) => ref.read(databaseProvider).collectionDao.getKnownCharacterSymbols(),
);

class GraphNotifier extends Notifier<GraphData> {
  AppDatabase get _db => ref.read(databaseProvider);

  @override
  GraphData build() => GraphData.empty('晨');

  /// Bumped by every focal change, so a slower, older request can't overwrite a newer one
  /// (e.g. the default 晨 finishing after /graph/日 was applied).
  int _gen = 0;

  // ── Public actions ──────────────────────────────────────────────────────────

  Future<void> setFocal(String symbol) async {
    final gen = ++_gen;
    final char = await _db.characterDao.getBySymbol(symbol);
    if (char == null || gen != _gen) return;

    final comps    = await _db.characterDao.getComponents(char.id);
    final radChars = await _db.graphDao.getCharactersByRadical(char.symbol);
    if (gen != _gen) return;

    final nodes   = <GraphNode>[];
    final edges   = <GraphEdge>[];
    final focalId = 'focal:${char.id}';

    nodes.add(GraphNode(
      id: focalId, type: GraphNodeType.focal,
      label: char.symbol, subLabel: char.hanViet.isEmpty ? null : char.hanViet,
      pinyin: char.pinyin, position: _canvasCenter,
    ));

    // Tier 1 — components on inner ring _r1
    final nc = comps.length;
    for (var i = 0; i < nc; i++) {
      final comp  = comps[i];
      final angle = (2 * pi * i / nc) - pi / 2;
      final pos   = _canvasCenter + Offset(cos(angle) * _r1, sin(angle) * _r1);
      final nodeId = 'comp:${comp.component.id}';
      nodes.add(GraphNode(
        id: nodeId, type: GraphNodeType.component,
        label: comp.component.symbol,
        subLabel: comp.component.hanViet.isEmpty ? null : comp.component.hanViet,
        pinyin: comp.component.pinyin.isEmpty ? null : comp.component.pinyin,
        componentType: comp.componentType,
        parentId: focalId, position: pos,
      ));
      edges.add(GraphEdge(fromId: focalId, toId: nodeId, type: GraphEdgeType.decomposition));
    }

    // Tier 1b — radical children on second ring _r1b (characters using this as radical)
    final nr = radChars.length;
    final angularOffset = nc > 0 ? (pi / max(nc, 1)) / 2 : 0.0;
    final radR = nc > 0 ? _r1b : _r1;
    for (var i = 0; i < nr; i++) {
      final rc     = radChars[i];
      final angle  = (2 * pi * i / max(nr, 1)) + angularOffset;
      final pos    = _canvasCenter + Offset(cos(angle) * radR, sin(angle) * radR);
      final nodeId = 'sib:${rc.id}';
      nodes.add(GraphNode(
        id: nodeId, type: GraphNodeType.sibling,
        label: rc.symbol, subLabel: rc.hanViet.isEmpty ? null : rc.hanViet,
        pinyin: rc.pinyin.isEmpty ? null : rc.pinyin,
        parentId: focalId, position: pos,
      ));
      edges.add(GraphEdge(fromId: focalId, toId: nodeId, type: GraphEdgeType.sibling));
    }

    _focalFan = _widestGap(nodes.where((n) => n.parentId == focalId).toList());
    _focalHidden = null;
    state = GraphData(focalSymbol: symbol, nodes: nodes, edges: edges, compoundPages: {});

    // The focal's own compound words (早晨, 清晨…), fanned into the emptiest direction.
    await _loadCompoundPage(char.id, focalId, page: 0, selfSymbol: char.symbol,
        radius: _rFocalWords);
  }

  // ── Focal compound fan ──────────────────────────────────────────────────────
  // The focal sits at the centre, so it has no direction of its own: its compounds go into
  // the widest angular gap between its ring nodes. While another node's children are open
  // they are hidden (avoids two fans overlapping) and come back when it is collapsed.

  double _focalFan = 0;
  ({String charId, String focalId, String symbol})? _focalHidden;

  static double _widestGap(List<GraphNode> ring) {
    if (ring.isEmpty) return 0; // right
    final a = ring.map((n) {
      final d = n.position - _canvasCenter;
      return atan2(d.dy, d.dx);
    }).toList()..sort();
    var best = 0.0, bestMid = 0.0;
    for (var i = 0; i < a.length; i++) {
      final from = a[i];
      final to = i + 1 < a.length ? a[i + 1] : a.first + 2 * pi;
      if (to - from > best) { best = to - from; bestMid = from + (to - from) / 2; }
    }
    return bestMid;
  }

  void _hideFocalCompounds() {
    final focal = state.nodes.where((n) => n.type == GraphNodeType.focal).firstOrNull;
    if (focal == null || !focal.id.startsWith('focal:')) return;
    final toRemove = state.nodes
        .where((n) => n.parentId == focal.id &&
            (n.type == GraphNodeType.compound || n.type == GraphNodeType.showMore))
        .map((n) => n.id)
        .toSet();
    if (toRemove.isEmpty) return;
    final charId = focal.id.replaceFirst('focal:', '');
    _focalHidden = (charId: charId, focalId: focal.id, symbol: focal.label);
    state = state.copyWith(
      nodes: state.nodes.where((n) => !toRemove.contains(n.id)).toList(),
      edges: state.edges.where((e) => !toRemove.contains(e.toId)).toList(),
      compoundPages: Map<String, int>.from(state.compoundPages)..remove(charId),
    );
  }

  Future<void> _restoreFocalCompounds() async {
    final h = _focalHidden;
    if (h == null) return;
    if (state.nodes.any((n) => n.isExpanded)) return; // something else is still open
    if (state.soundAnchor != null) return; // "Sounds like" ring uses the same radius
    _focalHidden = null;
    await _loadCompoundPage(h.charId, h.focalId, page: 0, selfSymbol: h.symbol,
        radius: _rFocalWords);
  }

  /// Tap on the focal character: close whatever else is open (component / related-character
  /// fans, the "Sounds like" ring) and bring back the focal's own compound words.
  /// Returns false when there was nothing to close (the caller then opens the card).
  Future<bool> showFocalWords() async {
    final hasOpen = state.nodes.any((n) => n.isExpanded) ||
        state.soundAnchor != null || _focalHidden != null;
    if (!hasOpen) return false;
    // Collapsing a node also removes its descendants, so take the first open one each time.
    for (var guard = 0; guard < 50; guard++) {
      final open = state.nodes.where((n) => n.isExpanded).firstOrNull;
      if (open == null) break;
      _collapseChildren(open.id);
    }
    if (state.soundAnchor != null) _clearSoundFamily();
    await _restoreFocalCompounds();
    return true;
  }

  /// Toggle the "sounds like" ring around the focal character: characters with
  /// exactly the same pinyin syllable and tone. They behave like siblings
  /// (tap → compound words, long-press → Dict). Returns false when nothing
  /// sounds like the focal character.
  Future<bool> toggleSoundFamily() async {
    if (state.soundAnchor != null) {
      _clearSoundFamily();
      await _restoreFocalCompounds();
      return true;
    }
    final focal = state.nodes.where((n) => n.type == GraphNodeType.focal).firstOrNull;
    if (focal == null || !focal.id.startsWith('focal:')) return false;

    final focalSymbol = state.focalSymbol;
    final focalPinyin = focal.pinyin ?? '';
    if (focalPinyin.isEmpty) return false;
    final charId = focal.id.replaceFirst('focal:', '');
    final alikes = await _db.graphDao.getSoundAlikes(charId, focalPinyin);
    // Focal may have changed while the query ran
    if (state.focalSymbol != focalSymbol || alikes.isEmpty) return false;
    _hideFocalCompounds(); // the ring sits where the focal's words are

    final newNodes = <GraphNode>[];
    final newEdges = <GraphEdge>[];
    final n = alikes.length;
    for (var i = 0; i < n; i++) {
      final m = alikes[i];
      final angle = (2 * pi * i / n) - pi / 2;
      final nodeId = 'snd:${m.id}';
      final reading = (m.hangul != null && m.hangul!.isNotEmpty)
          ? '${m.pinyin} · ${m.hangul}'
          : m.pinyin;
      newNodes.add(GraphNode(
        id: nodeId, type: GraphNodeType.sound,
        label: m.symbol, subLabel: m.hanViet.isEmpty ? null : m.hanViet,
        pinyin: reading.isEmpty ? null : reading,
        parentId: focal.id,
        position: _canvasCenter +
            Offset(cos(angle) * (_r2 + 10), sin(angle) * (_r2 + 10)),
      ));
      newEdges.add(GraphEdge(fromId: focal.id, toId: nodeId, type: GraphEdgeType.sound));
    }

    state = state.copyWith(
      nodes: [...state.nodes, ...newNodes],
      edges: [...state.edges, ...newEdges],
      soundAnchor: focalPinyin,
    );
    return true;
  }

  /// Remove the sound ring and anything expanded from it (compound words).
  void _clearSoundFamily() {
    final soundIds = state.nodes
        .where((n) => n.type == GraphNodeType.sound)
        .map((n) => n.id)
        .toSet();
    final removed = state.nodes
        .where((n) => soundIds.contains(n.id) || soundIds.contains(n.parentId))
        .map((n) => n.id)
        .toSet();
    state = state.copyWith(
      nodes: state.nodes.where((n) => !removed.contains(n.id)).toList(),
      edges: state.edges
          .where((e) => !removed.contains(e.toId) && !removed.contains(e.fromId))
          .toList(),
      clearSoundAnchor: true,
    );
  }

  Future<void> setFocalWord(String wordSimplified, List<String> charSymbols) async {
    final gen = ++_gen;
    final nodes = <GraphNode>[];
    final edges = <GraphEdge>[];
    final wordNodeId = 'word:$wordSimplified';

    // Center: the compound word
    nodes.add(GraphNode(
      id: wordNodeId, type: GraphNodeType.compound,
      label: wordSimplified, subLabel: null,
      position: _canvasCenter,
    ));

    // Ring: each character as an expandable sibling
    final n = charSymbols.length;
    for (var i = 0; i < n; i++) {
      final sym   = charSymbols[i];
      final angle = (2 * pi * i / n) - pi / 2;
      final pos   = _canvasCenter + Offset(cos(angle) * _r1, sin(angle) * _r1);
      final char  = await _db.characterDao.getBySymbol(sym);
      if (char == null) continue;
      final nodeId = 'sib:${char.id}';
      nodes.add(GraphNode(
        id: nodeId, type: GraphNodeType.sibling,
        label: char.symbol,
        subLabel: char.hanViet.isEmpty ? null : char.hanViet,
        pinyin: char.pinyin.isEmpty ? null : char.pinyin,
        parentId: wordNodeId, position: pos,
      ));
      edges.add(GraphEdge(fromId: wordNodeId, toId: nodeId, type: GraphEdgeType.compound));
    }

    if (gen != _gen) return;
    state = GraphData(focalSymbol: wordSimplified, nodes: nodes, edges: edges, compoundPages: {});
  }

  Future<void> expandComponent(String componentDbId, String excludeCharId) async {
    final compNodeId = 'comp:$componentDbId';
    final existing = state.nodes.firstWhere((n) => n.id == compNodeId,
        orElse: () => GraphNode(id: '', type: GraphNodeType.component, label: ''));
    if (existing.id.isEmpty) return;
    if (existing.isExpanded) {
      _collapseChildren(compNodeId);
      await _restoreFocalCompounds();
      return;
    }

    final siblings = await _db.graphDao.getSiblings(componentDbId, excludeCharId);
    if (siblings.isEmpty) return;
    _hideFocalCompounds();

    final compAngle = _angleOf(compNodeId);
    // Fixed ~48 px between neighbours (room for the Hán-Việt / pinyin labels under each
    // circle); the arc widens with the count, capped so it stays on the component's side.
    const sibStep = 48.0 / _r2;
    final sibSpread = min(sibStep * max(1, siblings.length - 1), pi * 0.75);
    final half = (siblings.length - 1) / 2.0;

    final newNodes = <GraphNode>[];
    final newEdges = <GraphEdge>[];

    for (var i = 0; i < siblings.length; i++) {
      final sib = siblings[i];
      final angle = compAngle + (i - half) * (sibSpread / max(1, siblings.length - 1));
      final pos = _canvasCenter + Offset(cos(angle) * _r2, sin(angle) * _r2);
      final nodeId = 'sib:${sib.id}';
      newNodes.add(GraphNode(
        id: nodeId, type: GraphNodeType.sibling,
        label: sib.symbol, subLabel: sib.hanViet.isEmpty ? null : sib.hanViet,
        pinyin: sib.pinyin.isEmpty ? null : sib.pinyin,
        parentId: compNodeId, position: pos,
      ));
      newEdges.add(GraphEdge(fromId: compNodeId, toId: nodeId, type: GraphEdgeType.sibling));
    }

    _markExpanded(compNodeId);
    state = state.copyWith(nodes: [...state.nodes, ...newNodes], edges: [...state.edges, ...newEdges]);
  }

  /// Expand/collapse compound chips for the focal node WITHOUT touching components or siblings
  Future<void> expandFocalCompounds(String charId, String focalNodeId, String charSymbol) async {
    final existing = state.nodes.firstWhere((n) => n.id == focalNodeId,
        orElse: () => GraphNode(id: '', type: GraphNodeType.focal, label: ''));
    if (existing.id.isEmpty) return;

    // Check if focal already has compound children
    final hasCompounds = state.nodes.any((n) =>
        n.parentId == focalNodeId && n.type == GraphNodeType.compound);

    if (hasCompounds) {
      // Collapse only compound children (not components/siblings)
      final toRemove = state.nodes
          .where((n) => n.parentId == focalNodeId &&
              (n.type == GraphNodeType.compound || n.type == GraphNodeType.showMore))
          .map((n) => n.id)
          .toSet();
      final updatedNodes = state.nodes.where((n) => !toRemove.contains(n.id)).toList();
      final updatedEdges = state.edges.where((e) => !toRemove.contains(e.toId)).toList();
      final newPages = Map<String, int>.from(state.compoundPages)..remove(charId);
      state = state.copyWith(nodes: updatedNodes, edges: updatedEdges, compoundPages: newPages);
    } else {
      await _loadCompoundPage(charId, focalNodeId, page: 0, selfSymbol: charSymbol);
    }
  }

  Future<void> expandSibling(String charDbId, String nodeId, String charSymbol) async {
    final existing = state.nodes.firstWhere((n) => n.id == nodeId,
        orElse: () => GraphNode(id: '', type: GraphNodeType.sibling, label: ''));
    if (existing.id.isEmpty) return;

    if (existing.isExpanded) {
      _collapseChildren(nodeId);
      await _restoreFocalCompounds();
      return;
    }
    _hideFocalCompounds();

    // Collapse any other expanded sibling first (one at a time)
    for (final n in List.of(state.nodes)) {
      if ((n.type == GraphNodeType.sibling || n.type == GraphNodeType.sound) &&
          n.isExpanded && n.id != nodeId) {
        _collapseChildren(n.id);
      }
    }

    await _loadCompoundPage(charDbId, nodeId, page: 0, selfSymbol: charSymbol);
    _markExpanded(nodeId);
  }

  Future<void> loadMoreCompounds(String charDbId, String parentNodeId, String charSymbol) async {
    final page = state.compoundPages[charDbId] ?? 1;
    await _loadCompoundPage(charDbId, parentNodeId, page: page, selfSymbol: charSymbol);
  }

  void removeLastCompoundPage(String charDbId, String parentNodeId) {
    // Type-filtered removal: only compound/showMore nodes — never touches components or siblings
    void removeCompoundChildren() {
      final toRemove = state.nodes
          .where((n) => n.parentId == parentNodeId &&
              (n.type == GraphNodeType.compound || n.type == GraphNodeType.showMore))
          .map((n) => n.id)
          .toSet();
      final updatedNodes = state.nodes.where((n) => !toRemove.contains(n.id)).toList();
      final updatedEdges = state.edges.where((e) => !toRemove.contains(e.toId)).toList();
      final newPages = Map<String, int>.from(state.compoundPages)..remove(charDbId);
      state = state.copyWith(nodes: updatedNodes, edges: updatedEdges, compoundPages: newPages);
    }

    final currentPage = state.compoundPages[charDbId] ?? 0;
    removeCompoundChildren();
    if (currentPage > 1) {
      _reloadPages(charDbId, parentNodeId, upToPage: currentPage - 2);
    }
  }

  Future<void> _reloadPages(String charDbId, String parentNodeId, {required int upToPage}) async {
    for (var p = 0; p <= upToPage; p++) {
      await _loadCompoundPage(charDbId, parentNodeId, page: p, selfSymbol: null);
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  Future<void> _loadCompoundPage(String charDbId, String parentNodeId,
      {required int page, required String? selfSymbol, double? radius}) async {
    final compounds = await _db.graphDao.getCompoundsPaged(
      charDbId, offset: page * _pageSize, limit: _pageSize,
    );
    // The graph may have moved on while the query ran (new focal, node collapsed).
    if (!state.nodes.any((n) => n.id == parentNodeId)) return;
    final isFocal = parentNodeId.startsWith('focal:');
    final r3 = radius ?? (isFocal ? _rFocalWords : _r3);

    final parentAngle = _angleOf(parentNodeId);
    final half = (_pageSize - 1) / 2.0;
    // Each page fans further around the parent angle
    final pageOffset = page * _spread * 0.85;

    // Remove existing pagination control nodes for this parent
    final showMoreId = 'more:$charDbId';
    final showLessId = 'less:$charDbId';
    final filteredNodes = state.nodes
        .where((n) => n.id != showMoreId && n.id != showLessId)
        .toList();
    final filteredEdges = state.edges
        .where((e) => e.toId != showMoreId && e.toId != showLessId)
        .toList();

    final newNodes = <GraphNode>[];
    final newEdges = <GraphEdge>[];

    for (var i = 0; i < compounds.length; i++) {
      final cw = compounds[i];
      // Skip if the compound IS the character itself (e.g. 明 listed as compound of 明)
      if (selfSymbol != null && cw.simplified == selfSymbol) continue;
      final angle = parentAngle + pageOffset + (i - half) * (_spread / max(1, _pageSize - 1));
      final pos = _canvasCenter + Offset(cos(angle) * r3, sin(angle) * r3);
      final nodeId = 'word:${cw.id}';
      if (filteredNodes.any((n) => n.id == nodeId)) continue;
      newNodes.add(GraphNode(
        id: nodeId, type: GraphNodeType.compound,
        label: cw.simplified, subLabel: cw.hanViet,
        parentId: parentNodeId, position: pos,
      ));
      newEdges.add(GraphEdge(fromId: parentNodeId, toId: nodeId, type: GraphEdgeType.compound));
    }

    final newPages = Map<String, int>.from(state.compoundPages);
    newPages[charDbId] = page + 1;

    // Show more only if full page returned AND new nodes were actually added
    // Only show pagination controls when actual new nodes were added
    if (newNodes.isNotEmpty) {
      if (compounds.length == _pageSize) {
        final angle = parentAngle + pageOffset + _spread * 0.65;
        final pos = _canvasCenter + Offset(cos(angle) * (r3 + 36), sin(angle) * (r3 + 36));
        newNodes.add(GraphNode(
          id: showMoreId, type: GraphNodeType.showMore,
          label: '+', subLabel: currentL10n().graphNodeMore, parentId: parentNodeId, position: pos,
        ));
        newEdges.add(GraphEdge(fromId: parentNodeId, toId: showMoreId, type: GraphEdgeType.compound));
      }
      if (page > 0) {
        final angle = parentAngle + pageOffset - _spread * 0.65;
        final pos = _canvasCenter + Offset(cos(angle) * (r3 + 36), sin(angle) * (r3 + 36));
        newNodes.add(GraphNode(
          id: showLessId, type: GraphNodeType.showMore,
          label: '−', subLabel: currentL10n().graphNodeLess, parentId: parentNodeId, position: pos,
        ));
        newEdges.add(GraphEdge(fromId: parentNodeId, toId: showLessId, type: GraphEdgeType.compound));
      }
    }

    state = state.copyWith(
      nodes: [...filteredNodes, ...newNodes],
      edges: [...filteredEdges, ...newEdges],
      compoundPages: newPages,
    );
  }

  void _collapseChildren(String parentId) {
    final toRemove = <String>{};
    _collectDescendants(parentId, toRemove);
    final updatedNodes = state.nodes
        .where((n) => !toRemove.contains(n.id))
        .map((n) => n.id == parentId ? n.copyWith(isExpanded: false) : n)
        .toList();
    final updatedEdges = state.edges.where((e) => !toRemove.contains(e.toId)).toList();
    // M3: use exact prefix matching to avoid false-positive UUID substring matches
    final newPages = Map<String, int>.from(state.compoundPages)
      ..removeWhere((k, _) => toRemove.contains('sib:$k') ||
          toRemove.contains('snd:$k') || toRemove.contains('focal:$k'));
    state = state.copyWith(nodes: updatedNodes, edges: updatedEdges, compoundPages: newPages);
  }

  void _collectDescendants(String parentId, Set<String> result) {
    for (final node in state.nodes.where((n) => n.parentId == parentId)) {
      result.add(node.id);
      _collectDescendants(node.id, result);
    }
  }

  void _markExpanded(String nodeId) {
    state = state.copyWith(
      nodes: state.nodes.map((n) => n.id == nodeId ? n.copyWith(isExpanded: true) : n).toList(),
    );
  }

  double _angleOf(String nodeId) {
    if (nodeId.startsWith('focal:')) return _focalFan;
    final node = state.nodes.firstWhere((n) => n.id == nodeId,
        orElse: () => GraphNode(
            id: '', type: GraphNodeType.component, label: '',
            position: _canvasCenter + const Offset(1, 0)));
    final diff = node.position - _canvasCenter;
    return atan2(diff.dy, diff.dx);
  }
}

final graphProvider = NotifierProvider<GraphNotifier, GraphData>(GraphNotifier.new);

/// Persists the active Korean graph search across ZH↔KR mode switches.
class KoreanGraphSearchNotifier extends Notifier<({String simplified, String hangul})?> {
  @override
  ({String simplified, String hangul})? build() => null;
  void set(({String simplified, String hangul})? v) => state = v;
}

final koreanGraphSearchProvider = NotifierProvider<
    KoreanGraphSearchNotifier, ({String simplified, String hangul})?>(
  KoreanGraphSearchNotifier.new,
);

/// Korean pivot words — keyed by pivot character symbol (e.g. '学')
final koreanPivotProvider = FutureProvider.family<
    ({List<CompoundWord> kr, List<CompoundWord> zh}), String>(
  (ref, symbol) =>
      ref.read(databaseProvider).graphDao.getKoreanPivotWords(symbol),
);

/// Component characters for a Korean word — keyed by simplified Chinese form (e.g. '学校')
final koreanWordComponentsProvider = FutureProvider.family<List<Character>, String>(
  (ref, simplified) =>
      ref.read(databaseProvider).graphDao.getWordComponents(simplified),
);
