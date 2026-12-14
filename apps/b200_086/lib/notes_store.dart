import 'package:flutter/foundation.dart';

import 'note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 0;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void addNote({required String title, required String body}) {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty && trimmedBody.isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: 'note-${_nextId++}',
        title: trimmedTitle.isEmpty ? 'Untitled' : trimmedTitle,
        body: trimmedBody,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deleteNote(String id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
