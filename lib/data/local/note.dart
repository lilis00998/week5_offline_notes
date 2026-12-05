class Note {
  final int? id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool dirty;

  const Note({
    this.id,
    required this.title,
    this.body = '',
    required this.updatedAt,
    this.dirty = true,
  });

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'body': body,
      'updated_at': updatedAt.toIso8601String(),
      'dirty': dirty ? 1 : 0,
    };
  }

  factory Note.fromMap(Map<String, Object?> map) {
    final rawUpdatedAt = map['updated_at']?.toString() ?? '';
    return Note(
      id: (map['id'] as num?)?.toInt(),
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      updatedAt: DateTime.tryParse(rawUpdatedAt) ?? DateTime.now(),
      dirty: ((map['dirty'] as num?)?.toInt() ?? 0) == 1,
    );
  }
}