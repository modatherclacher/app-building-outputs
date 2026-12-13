import 'package:flutter/foundation.dart';

import '../models/note.dart';

/// Holds the in-memory list of notes and notifies listeners on changes.
class NotesStore extends ChangeNotifier {
  final List<Note> _notes = [];

  /// Newest note first.
  List<Note> get notes => List.unmodifiable(_notes);

  void add(Note note) {
    _notes.insert(0, note);
    notifyListeners();
  }

  void remove(Note note) {
    _notes.removeWhere((n) => n.id == note.id);
    notifyListeners();
  }

  /// Re-inserts a note at [index]; used by the undo action after a delete.
  void insert(int index, Note note) {
    _notes.insert(index, note);
    notifyListeners();
  }
}
