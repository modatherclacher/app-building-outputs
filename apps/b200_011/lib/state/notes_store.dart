import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore({List<Note>? initialNotes})
      : _notes = List<Note>.of(initialNotes ?? const <Note>[]),
        _nextId = (initialNotes?.length ?? 0) + 1;

  final List<Note> _notes;
  int _nextId;

  List<Note> get notes => List<Note>.unmodifiable(_notes);
  bool get isEmpty => _notes.isEmpty;
  int get count => _notes.length;

  void addNote({required String title, required String body}) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: 'note-${_nextId++}',
        title: trimmedTitle,
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateNote(String id, {required String title, required String body}) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) {
      return;
    }
    _notes[index] = _notes[index].copyWith(
      title: title.trim(),
      body: body.trim(),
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
