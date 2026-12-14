import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes {
    final sorted = List<Note>.of(_notes);
    sorted.sort((a, b) {
      if (a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return List<Note>.unmodifiable(sorted);
  }

  int get count => _notes.length;

  Note? byId(String id) {
    for (final note in _notes) {
      if (note.id == id) {
        return note;
      }
    }
    return null;
  }

  void upsert(Note note) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) {
      _notes.add(note);
    } else {
      _notes[index] = note;
    }
    notifyListeners();
  }

  void togglePin(String id) {
    final note = byId(id);
    if (note == null) {
      return;
    }
    upsert(note.copyWith(pinned: !note.pinned, updatedAt: note.updatedAt));
  }

  void remove(String id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }

  void restore(Note note) {
    if (byId(note.id) == null) {
      _notes.add(note);
      notifyListeners();
    }
  }
}
