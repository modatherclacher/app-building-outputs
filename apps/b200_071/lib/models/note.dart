class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.pinned = false,
  });

  factory Note.create({required String title, required String body}) {
    final now = DateTime.now();
    return Note(
      id: '${now.microsecondsSinceEpoch}',
      title: title,
      body: body,
      createdAt: now,
      updatedAt: now,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool pinned;

  Note copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    bool? pinned,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pinned: pinned ?? this.pinned,
    );
  }
}
