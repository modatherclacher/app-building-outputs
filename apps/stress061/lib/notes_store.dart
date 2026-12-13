import 'package:flutter/foundation.dart';

import 'note.dart';

/// In-memory store for notes. Notifies listeners whenever notes change.
class NotesStore extends ChangeNotifier {
  NotesStore() {
    _notes.add(
      Note(
        id: 'seed',
        title: 'Welcome to your notes',
        body: 'Tap the + button to add a note. Swipe a note to delete it.',
        createdAt: DateTime.now(),
      ),
    );
  }

  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  void add({required String title, required String body}) {
    _notes.add(
      Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}
