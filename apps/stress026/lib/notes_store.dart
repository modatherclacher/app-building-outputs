import 'package:flutter/widgets.dart';

import 'note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore() {
    _notes
      ..add(Note(
        id: 'seed-1',
        title: 'Welcome',
        body: 'Tap the + button to add a note.',
        createdAt: DateTime.now(),
      ))
      ..add(Note(
        id: 'seed-2',
        title: 'Ideas',
        body: 'Write down anything you want to remember later.',
        createdAt: DateTime.now(),
      ));
  }

  final List<Note> _notes = [];

  List<Note> get notes {
    final sorted = [..._notes]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  void add({required String title, required String body}) {
    _notes.add(Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  void update(String id, {required String title, required String body}) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    final old = _notes[index];
    _notes[index] = Note(
      id: old.id,
      title: title.trim(),
      body: body.trim(),
      createdAt: old.createdAt,
    );
    notifyListeners();
  }

  void remove(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }

  void insert(Note note) {
    _notes.add(note);
    notifyListeners();
  }
}

class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({super.key, required NotesStore store, required super.child})
      : super(notifier: store);

  static NotesStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NotesScope>()!.notifier!;
}
