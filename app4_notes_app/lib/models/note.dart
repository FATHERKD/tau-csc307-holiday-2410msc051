enum NoteKind { note, task }

class NoteDraft {
  const NoteDraft({
    required this.title,
    required this.body,
    this.kind = NoteKind.note,
    this.completed = false,
    this.pinned = false,
  });
  final String title;
  final String body;
  final NoteKind kind;
  final bool completed;
  final bool pinned;
}

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.kind = NoteKind.note,
    this.completed = false,
    this.pinned = false,
  });
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final NoteKind kind;
  final bool completed;
  final bool pinned;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'kind': kind.name,
    'completed': completed,
    'pinned': pinned,
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    for (final key in [
      'id',
      'title',
      'body',
      'createdAt',
      'updatedAt',
      'kind',
    ]) {
      if (json[key] is! String || (json[key] as String).trim().isEmpty) {
        throw FormatException('Invalid note field: $key');
      }
    }
    if (json['completed'] is! bool ||
        json['pinned'] is! bool ||
        !NoteKind.values.any((kind) => kind.name == json['kind'])) {
      throw const FormatException('Invalid note status or kind.');
    }
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      kind: NoteKind.values.byName(json['kind'] as String),
      completed: json['completed'] as bool,
      pinned: json['pinned'] as bool,
    );
  }

  Note copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    NoteKind? kind,
    bool? completed,
    bool? pinned,
  }) => Note(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    kind: kind ?? this.kind,
    completed: completed ?? this.completed,
    pinned: pinned ?? this.pinned,
  );
}
