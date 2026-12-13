import 'package:flutter/material.dart';

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
}

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = [
    Note(
      id: 'seed-1',
      title: 'Welcome to Notes',
      body: 'Tap the + button to add your first note.',
      createdAt: DateTime.now(),
    ),
  ];

  List<Note> get notes => List.unmodifiable(_notes);

  void add(String title, String body) {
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
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}
