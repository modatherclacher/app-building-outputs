import 'dart:ui' show Brightness, Color;

enum NoteLabel {
  none('بدون تصنيف', Color(0xFF8A8479), Color(0xFFA39C90)),
  work('عمل', Color(0xFF5C806B), Color(0xFF93B7A0)),
  personal('شخصي', Color(0xFFB1735C), Color(0xFFD6A08A)),
  ideas('أفكار', Color(0xFF657F9B), Color(0xFF97B2CE)),
  study('دراسة', Color(0xFFA4874A), Color(0xFFD0B577));

  const NoteLabel(this.label, this.lightColor, this.darkColor);

  final String label;
  final Color lightColor;
  final Color darkColor;

  Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  static NoteLabel fromName(String? name) {
    for (final value in NoteLabel.values) {
      if (value.name == name) return value;
    }
    return NoteLabel.none;
  }
}

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.label,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final NoteLabel label;
  final DateTime updatedAt;

  String get displayTitle => title.trim().isEmpty ? 'بدون عنوان' : title.trim();

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;

  Note copyWith({
    String? id,
    String? title,
    String? body,
    NoteLabel? label,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      label: label ?? this.label,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
