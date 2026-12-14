import 'package:flutter/foundation.dart';

/// A single exercise in the workout log.
class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.completed = false,
  });

  final int id;
  final String name;
  final int sets;
  final int reps;
  final bool completed;

  int get totalReps => sets * reps;

  WorkoutEntry copyWith({String? name, int? sets, int? reps, bool? completed}) {
    return WorkoutEntry(
      id: id,
      name: name ?? this.name,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      completed: completed ?? this.completed,
    );
  }
}

/// In-memory workout state. Resets when the app restarts.
class WorkoutLog extends ChangeNotifier {
  final List<WorkoutEntry> _entries = <WorkoutEntry>[];
  int _nextId = 1;

  List<WorkoutEntry> get entries => List<WorkoutEntry>.unmodifiable(_entries);

  int get exerciseCount => _entries.length;

  int get totalSets => _entries.fold<int>(0, (sum, entry) => sum + entry.sets);

  int get totalReps => _entries.fold<int>(0, (sum, entry) => sum + entry.totalReps);

  int get completedCount =>
      _entries.where((entry) => entry.completed).length;

  bool get isEmpty => _entries.isEmpty;

  void add({required String name, required int sets, required int reps}) {
    _entries.add(
      WorkoutEntry(id: _nextId++, name: name.trim(), sets: sets, reps: reps),
    );
    notifyListeners();
  }

  void update(WorkoutEntry entry) {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) return;
    _entries[index] = entry;
    notifyListeners();
  }

  void remove(int id) {
    _entries.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void toggleCompleted(int id) {
    final index = _entries.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final entry = _entries[index];
    _entries[index] = entry.copyWith(completed: !entry.completed);
    notifyListeners();
  }
}
