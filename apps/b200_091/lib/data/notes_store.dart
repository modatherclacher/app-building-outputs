import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void addNote({required String title, required String body}) {
    _notes.insert(
      0,
      Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateNote({
    required String id,
    required String title,
    required String body,
  }) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }
    _notes[index] = _notes[index].copyWith(title: title.trim(), body: body.trim());
    notifyListeners();
  }

  void deleteNote(String id) {
    final int before = _notes.length;
    _notes.removeWhere((Note note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
