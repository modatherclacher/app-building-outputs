class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  String get displayTitle => title.isEmpty ? 'Untitled' : title;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;
}
