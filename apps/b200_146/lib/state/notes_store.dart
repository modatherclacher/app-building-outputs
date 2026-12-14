import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  int get count => _notes.length;

  Note? noteById(String id) {
    for (final note in _notes) {
      if (note.id == id) {
        return note;
      }
    }
    return null;
  }

  void add(Note note) {
    _notes.insert(0, note);
    notifyListeners();
  }

  void update(Note note) {
    final int index = _notes.indexWhere((Note item) => item.id == note.id);
    if (index == -1) {
      return;
    }
    _notes[index] = note;
    notifyListeners();
  }

  void remove(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}
