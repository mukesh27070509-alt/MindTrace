enum JournalEntryType {
  reflection('Reflection'),
  observation('Observation'),
  goal('Goal'),
  confidence('Confidence Log');

  const JournalEntryType(this.label);
  final String label;

  static JournalEntryType fromKey(String key) {
    return JournalEntryType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => JournalEntryType.reflection,
    );
  }
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.confidenceRating = 3,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String content;
  final JournalEntryType type;
  final DateTime createdAt;
  final int confidenceRating;
  final List<String> tags;

  JournalEntry copyWith({
    String? title,
    String? content,
    JournalEntryType? type,
    int? confidenceRating,
    List<String>? tags,
  }) {
    return JournalEntry(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      createdAt: createdAt,
      confidenceRating: confidenceRating ?? this.confidenceRating,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'type': type.name,
        'createdAt': createdAt.toIso8601String(),
        'confidenceRating': confidenceRating,
        'tags': tags,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    final rawTags = (json['tags'] as List<dynamic>?) ?? const [];
    return JournalEntry(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Entry',
      content: json['content'] as String? ?? '',
      type: JournalEntryType.fromKey(json['type'] as String? ?? 'reflection'),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      confidenceRating: (json['confidenceRating'] as num?)?.toInt() ?? 3,
      tags: rawTags.map((e) => e.toString()).toList(),
    );
  }
}
