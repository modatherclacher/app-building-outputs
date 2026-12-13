import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory state for the workout log.
class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = [];
  int _counter = 0;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  Exercise? exercise(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(id: _nextId(), name: trimmed));
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((exercise) => exercise.id == id);
    notifyListeners();
  }

  void addSet(String exerciseId, {required int reps, double? weightKg}) {
    final index = _indexById(exerciseId);
    if (index == -1 || reps <= 0) return;
    final current = _exercises[index];
    _exercises[index] = current.copyWith(sets: [
      ...current.sets,
      ExerciseSet(id: _nextId(), reps: reps, weightKg: weightKg),
    ]);
    notifyListeners();
  }

  void toggleSet(String exerciseId, String setId) {
    final index = _indexById(exerciseId);
    if (index == -1) return;
    final current = _exercises[index];
    _exercises[index] = current.copyWith(sets: [
      for (final set in current.sets)
        if (set.id == setId) set.copyWith(done: !set.done) else set,
    ]);
    notifyListeners();
  }

  void removeSet(String exerciseId, String setId) {
    final index = _indexById(exerciseId);
    if (index == -1) return;
    final current = _exercises[index];
    _exercises[index] = current.copyWith(
      sets: current.sets.where((set) => set.id != setId).toList(),
    );
    notifyListeners();
  }

  int _indexById(String exerciseId) =>
      _exercises.indexWhere((exercise) => exercise.id == exerciseId);

  String _nextId() => 'id${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
}
