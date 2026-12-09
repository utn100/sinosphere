import 'graph_node.dart';
import 'graph_edge.dart';

class GraphData {
  final String focalSymbol;
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final Map<String, int> compoundPages; // characterId → current loaded page count
  /// Symbol of the phonetic component whose sound family is currently shown
  /// around the focal node, or null when the sound-family ring is off.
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

  static GraphData empty(String symbol) => GraphData(
    focalSymbol: symbol, nodes: [], edges: [], compoundPages: {},
  );
}
