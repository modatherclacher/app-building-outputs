import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesController extends ChangeNotifier {
  NotesController({List<Note> initialNotes = const []})
    : _notes = List<Note>.of(initialNotes);

  factory NotesController.seeded() {
    final now = DateTime.now();
    return NotesController(
      initialNotes: [
        Note(
          id: 'seed-work',
          title: 'أفكار لاجتماع الأسبوع',
          body: 'مراجعة أولويات الربع القادم،\nتوزيع المهام، وتحديد موعد العرض التقديمي.',
          label: NoteLabel.work,
          updatedAt: now.subtract(const Duration(minutes: 42)),
        ),
        Note(
          id: 'seed-ideas',
          title: 'كتاب أنصح به',
          body: '«العادات الذرية» — فكرة صغيرة كل يوم تصنع فرقًا كبيرًا مع الوقت.',
          label: NoteLabel.ideas,
          updatedAt: now.subtract(const Duration(hours: 5, minutes: 10)),
        ),
        Note(
          id: 'seed-personal',
          title: 'قائمة نهاية الأسبوع',
          body:
              'شراء القهوة والخضار،\nالاتصال بالعائلة،\nمشي مسائي في الحديقة.',
          label: NoteLabel.personal,
          updatedAt: now.subtract(const Duration(days: 1, hours: 2)),
        ),
      ],
    );
  }

  final List<Note> _notes;

  int get count => _notes.length;

  List<Note> get allNotes {
    final sorted = List<Note>.of(_notes)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<Note>.unmodifiable(sorted);
  }

  List<Note> search(String query) {
    final sorted = List<Note>.of(_notes)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final tokens = _normalize(query)
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return List<Note>.unmodifiable(sorted);

    return List<Note>.unmodifiable(
      sorted.where((note) {
        final haystack = _normalize(
          '${note.displayTitle}\n${note.body}\n${note.label.label}',
        );
        return tokens.every(haystack.contains);
      }),
    );
  }

  void save(Note note) {
    final index = _notes.indexWhere((existing) => existing.id == note.id);
    if (index == -1) {
      _notes.add(note);
    } else {
      _notes[index] = note;
    }
    notifyListeners();
  }

  void delete(String id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) notifyListeners();
  }

  static String _normalize(String input) {
    var text = input.toLowerCase().trim();
    text = text.replaceAll(RegExp('[\u064B-\u0652\u0640]'), '');
    text = text
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
    return text;
  }
}
