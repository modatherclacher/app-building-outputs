import 'package:flutter/foundation.dart';

import 'models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 0;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void add({required String title, required String body}) {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: 'note-${_nextId++}',
        title: trimmedTitle,
        body: trimmedBody,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    final int before = _notes.length;
    _notes.removeWhere((Note note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
