import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore() {
    _notes.addAll([
      Note(
        id: 'seed-1',
        title: 'Welcome to Notes',
        body: 'Tap the + button to add a note. Swipe a note left to delete it.',
        createdAt: DateTime.now(),
      ),
      Note(
        id: 'seed-2',
        title: 'Ideas',
        body: 'Shortcuts, recipes, code snippets — anything worth keeping.',
        createdAt: DateTime.now(),
      ),
    ]);
  }

  final List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  void add(Note note) {
    _notes.insert(0, note);
    notifyListeners();
  }

  void remove(Note note) {
    _notes.removeWhere((n) => n.id == note.id);
    notifyListeners();
  }
}
