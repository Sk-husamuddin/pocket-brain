/// Graph group for coloring
enum GraphGroup {
  ideas,
  tasks,
  people,
  things,
}

/// Edge kind
enum EdgeKind {
  related,
  samePerson,
  similarText,
}

/// Graph node
class GraphNode {
  final String id;
  final String entryId;
  final String label;
  final String type;
  final GraphGroup group;
  final int weight;
  final bool stale;
  final DateTime createdAt;
  
  const GraphNode({
    required this.id,
    required this.entryId,
    required this.label,
    required this.type,
    required this.group,
    required this.weight,
    required this.stale,
    required this.createdAt,
  });
  
  factory GraphNode.fromJson(Map<String, dynamic> json) {
    return GraphNode(
      id: json['id'] as String,
      entryId: json['entry_id'] as String,
      label: json['label'] as String,
      type: json['type'] as String,
      group: GraphGroup.values.firstWhere(
        (e) => e.name == json['group'],
        orElse: () => GraphGroup.things,
      ),
      weight: json['weight'] as int,
      stale: json['stale'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'entry_id': entryId,
    'label': label,
    'type': type,
    'group': group.name,
    'weight': weight,
    'stale': stale,
    'created_at': createdAt.toIso8601String(),
  };
}

/// Graph edge
class GraphEdge {
  final String source;
  final String target;
  final EdgeKind kind;
  final double weight;
  
  const GraphEdge({
    required this.source,
    required this.target,
    required this.kind,
    required this.weight,
  });
  
  factory GraphEdge.fromJson(Map<String, dynamic> json) {
    return GraphEdge(
      source: json['source'] as String,
      target: json['target'] as String,
      kind: EdgeKind.values.firstWhere(
        (e) => e.name == json['kind'],
        orElse: () => EdgeKind.related,
      ),
      weight: (json['weight'] as num).toDouble(),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'source': source,
    'target': target,
    'kind': kind.name,
    'weight': weight,
  };
}

/// Graph response
class GraphResponse {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final int total;
  final bool capped;
  
  const GraphResponse({
    required this.nodes,
    required this.edges,
    required this.total,
    required this.capped,
  });
  
  factory GraphResponse.fromJson(Map<String, dynamic> json) {
    return GraphResponse(
      nodes: (json['nodes'] as List).map((n) => GraphNode.fromJson(n)).toList(),
      edges: (json['edges'] as List).map((e) => GraphEdge.fromJson(e)).toList(),
      total: json['total'] as int,
      capped: json['capped'] as bool,
    );
  }
}