/// Entry types as defined in the contract
enum EntryType {
  todo,
  idea,
  schedule,
  tablet,
  khata,
  math,
  place,
  thing,
  other,
  unsure,
}

/// Entry source
enum EntrySource {
  photo,
  voice,
  text,
}

/// Entry status
enum EntryStatus {
  saved,
  needsConfirm,
  discarded,
}

/// Risk tier
enum RiskTier {
  low,
  medium,
  high,
}

/// Flag for validation issues
class EntryFlag {
  final String code;
  final Map<String, dynamic> data;
  
  const EntryFlag({
    required this.code,
    this.data = const {},
  });
  
  factory EntryFlag.fromJson(Map<String, dynamic> json) {
    return EntryFlag(
      code: json['code'] as String,
      data: Map<String, dynamic>.from(json),
    );
  }
  
  Map<String, dynamic> toJson() => {'code': code, ...data};
}

/// Link to another entry
class EntryLink {
  final String targetId;
  final String kind; // related, same_person, similar_text
  final double weight;
  
  const EntryLink({
    required this.targetId,
    required this.kind,
    required this.weight,
  });
  
  factory EntryLink.fromJson(Map<String, dynamic> json) {
    return EntryLink(
      targetId: json['target_id'] as String,
      kind: json['kind'] as String,
      weight: (json['weight'] as num).toDouble(),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'target_id': targetId,
    'kind': kind,
    'weight': weight,
  };
}

/// Main Entry model
class Entry {
  final String id;
  final EntryType type;
  final String title;
  final String body;
  final Map<String, dynamic> fields;
  final List<String> tags;
  final EntrySource source;
  final EntryStatus status;
  final RiskTier riskTier;
  final double? confidence;
  final List<EntryFlag> flags;
  final DateTime? dueAt;
  final bool done;
  final String? cropRef;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int revision;
  final List<EntryLink> links;
  
  const Entry({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.fields,
    required this.tags,
    required this.source,
    required this.status,
    required this.riskTier,
    this.confidence,
    required this.flags,
    this.dueAt,
    required this.done,
    this.cropRef,
    required this.createdAt,
    required this.updatedAt,
    required this.revision,
    required this.links,
  });
  
  factory Entry.fromJson(Map<String, dynamic> json) {
    return Entry(
      id: json['id'] as String,
      type: EntryType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => EntryType.other,
      ),
      title: json['title'] as String,
      body: json['body'] as String,
      fields: Map<String, dynamic>.from(json['fields'] ?? {}),
      tags: List<String>.from(json['tags'] ?? []),
      source: EntrySource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => EntrySource.text,
      ),
      status: EntryStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => EntryStatus.saved,
      ),
      riskTier: RiskTier.values.firstWhere(
        (e) => e.name == json['risk_tier'],
        orElse: () => RiskTier.low,
      ),
      confidence: json['confidence'] != null ? (json['confidence'] as num).toDouble() : null,
      flags: (json['flags'] as List? ?? []).map((f) => EntryFlag.fromJson(f as Map<String, dynamic>)).toList(),
      dueAt: json['due_at'] != null ? DateTime.parse(json['due_at'] as String) : null,
      done: json['done'] as bool? ?? false,
      cropRef: json['crop_ref'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      revision: json['revision'] as int? ?? 1,
      links: (json['links'] as List? ?? []).map((l) => EntryLink.fromJson(l as Map<String, dynamic>)).toList(),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'body': body,
    'fields': fields,
    'tags': tags,
    'source': source.name,
    'status': status.name,
    'risk_tier': riskTier.name,
    'confidence': confidence,
    'flags': flags.map((f) => f.toJson()).toList(),
    'due_at': dueAt?.toIso8601String(),
    'done': done,
    'crop_ref': cropRef,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'revision': revision,
    'links': links.map((l) => l.toJson()).toList(),
  };
  
  Entry copyWith({
    String? id,
    EntryType? type,
    String? title,
    String? body,
    Map<String, dynamic>? fields,
    List<String>? tags,
    EntrySource? source,
    EntryStatus? status,
    RiskTier? riskTier,
    double? confidence,
    List<EntryFlag>? flags,
    DateTime? dueAt,
    bool? done,
    String? cropRef,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? revision,
    List<EntryLink>? links,
  }) {
    return Entry(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      fields: fields ?? this.fields,
      tags: tags ?? this.tags,
      source: source ?? this.source,
      status: status ?? this.status,
      riskTier: riskTier ?? this.riskTier,
      confidence: confidence ?? this.confidence,
      flags: flags ?? this.flags,
      dueAt: dueAt ?? this.dueAt,
      done: done ?? this.done,
      cropRef: cropRef ?? this.cropRef,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      links: links ?? this.links,
    );
  }
  
  /// Get category color for this entry type
  static String categoryForType(EntryType type) {
    switch (type) {
      case EntryType.idea:
        return 'ideas';
      case EntryType.todo:
      case EntryType.schedule:
        return 'tasks';
      case EntryType.khata:
        return 'people';
      case EntryType.tablet:
      case EntryType.math:
      case EntryType.place:
      case EntryType.thing:
        return 'things';
      default:
        return 'system';
    }
  }
  
  /// Check if entry has sum_mismatch flag
  bool get hasSumMismatch => flags.any((f) => f.code == 'sum_mismatch');
  
  /// Check if entry is high risk
  bool get isHighRisk => riskTier == RiskTier.high;
}