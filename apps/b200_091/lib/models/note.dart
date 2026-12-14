class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  String get displayTitle => title.trim().isEmpty ? 'Untitled note' : title.trim();

  String get preview =>
      body.trim().isEmpty ? 'No additional text' : body.trim().split('\n').first;

  Note copyWith({String? title, String? body}) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
    );
  }
}
