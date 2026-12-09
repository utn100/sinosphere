import 'graph_node.dart';
import 'graph_edge.dart';

class GraphData {
  final String focalSymbol;
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final Map<String, int> compoundPages; // characterId → current loaded page count
  /// Pinyin of the focal character whose "sounds like" rings are currently
  /// shown, or null when the rings are off.
  final String? soundAnchor;

  const GraphData({
    required this.focalSymbol,
    required this.nodes,
    required this.edges,
    required this.compoundPages,
    this.soundAnchor,
  });

  GraphData copyWith({
    String? focalSymbol,
    List<GraphNode>? nodes,
    List<GraphEdge>? edges,
    Map<String, int>? compoundPages,
    String? soundAnchor,
    bool clearSoundAnchor = false,
  }) => GraphData(
    focalSymbol: focalSymbol ?? this.focalSymbol,
    nodes: nodes ?? this.nodes,
    edges: edges ?? this.edges,
    compoundPages: compoundPages ?? this.compoundPages,
    soundAnchor: clearSoundAnchor ? null : (soundAnchor ?? this.soundAnchor),
  );

  /// What should actually be drawn. While the "sounds like" ring is on, the
  /// sibling characters — and anything expanded from them (their compound
  /// words, "more" chips) — are hidden so only the sound-alikes remain.
  /// Hidden nodes stay in [nodes], so turning the ring off restores them.
  GraphData visible() {
    if (soundAnchor == null) return this;
    final hidden = <String>{
      for (final n in nodes)
        if (n.type == GraphNodeType.sibling) n.id,
    };
    var grew = true;
    while (grew) {
      grew = false;
      for (final n in nodes) {
        if (!hidden.contains(n.id) && hidden.contains(n.parentId)) {
          hidden.add(n.id);
          grew = true;
        }
      }
    }
    return GraphData(
      focalSymbol: focalSymbol,
      nodes: nodes.where((n) => !hidden.contains(n.id)).toList(),
      edges: edges
          .where((e) => !hidden.contains(e.fromId) && !hidden.contains(e.toId))
          .toList(),
      compoundPages: compoundPages,
      soundAnchor: soundAnchor,
    );
  }

  static GraphData empty(String symbol) => GraphData(
    focalSymbol: symbol, nodes: [], edges: [], compoundPages: {},
  );
}
