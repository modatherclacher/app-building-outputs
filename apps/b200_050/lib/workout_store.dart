import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 0;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets => _exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get completedSets =>
      _exercises.fold(0, (sum, e) => sum + e.completedSets);

  int get totalReps => _exercises.fold(0, (sum, e) => sum + e.totalReps);

  Exercise? _find(String exerciseId) {
    for (final exercise in _exercises) {
      if (exercise.id == exerciseId) return exercise;
    }
    return null;
  }

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(
      Exercise(id: 'ex-${_nextId++}', name: trimmed),
    );
    notifyListeners();
  }

  void removeExercise(String exerciseId) {
    _exercises.removeWhere((exercise) => exercise.id == exerciseId);
    notifyListeners();
  }

  void addSet(String exerciseId) {
    final exercise = _find(exerciseId);
    if (exercise == null) return;
    final lastReps = exercise.sets.isEmpty ? 10 : exercise.sets.last.reps;
    exercise.sets.add(WorkoutSet(reps: lastReps));
    notifyListeners();
  }

  void removeSet(String exerciseId, int index) {
    final exercise = _find(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    if (exercise.sets.length == 1) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void changeReps(String exerciseId, int index, int delta) {
    final exercise = _find(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    final set = exercise.sets[index];
    set.reps = (set.reps + delta).clamp(1, 999);
    notifyListeners();
  }

  void toggleSet(String exerciseId, int index) {
    final exercise = _find(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets[index].completed = !exercise.sets[index].completed;
    notifyListeners();
  }

  void resetProgress() {
    for (final exercise in _exercises) {
      for (final set in exercise.sets) {
        set.completed = false;
      }
    }
    notifyListeners();
  }

  void clearAll() {
    _exercises.clear();
    notifyListeners();
  }
}
