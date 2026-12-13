import 'package:flutter/foundation.dart';

import '../models/todo.dart';

enum TodoFilter { all, active, done }

class TodoStore extends ChangeNotifier {
  TodoStore();

  factory TodoStore.withSeedData() {
    final store = TodoStore();
    final now = DateTime.now();
    store._todos.addAll([
      Todo(
        id: 'seed-1',
        title: 'Ship the MVP',
        priority: Priority.high,
        createdAt: now,
      ),
      Todo(
        id: 'seed-2',
        title: 'Review the pull request',
        priority: Priority.medium,
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      Todo(
        id: 'seed-3',
        title: 'Water the plants',
        priority: Priority.low,
        done: true,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    ]);
    return store;
  }

  final List<Todo> _todos = [];
  TodoFilter _filter = TodoFilter.all;

  TodoFilter get filter => _filter;
  int get totalCount => _todos.length;
  int get remainingCount => _todos.where((t) => !t.done).length;
  int get completedCount => _todos.where((t) => t.done).length;

  List<Todo> get todos {
    final result = switch (_filter) {
      TodoFilter.all => List.of(_todos),
      TodoFilter.active => _todos.where((t) => !t.done).toList(),
      TodoFilter.done => _todos.where((t) => t.done).toList(),
    };
    result.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      final byPriority = b.priority.index.compareTo(a.priority.index);
      if (byPriority != 0) return byPriority;
      return b.createdAt.compareTo(a.createdAt);
    });
    return result;
  }

  void setFilter(TodoFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void add(String title, Priority priority) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _todos.add(Todo(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: trimmed,
      priority: priority,
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  void toggle(String id) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _todos[index] = _todos[index].copyWith(done: !_todos[index].done);
    notifyListeners();
  }

  void remove(String id) {
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void clearCompleted() {
    _todos.removeWhere((t) => t.done);
    notifyListeners();
  }
}
