import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory state for the workout log.
///
/// The log is seeded with a starter session so the UI is meaningful on first
/// launch; everything lives in memory for the lifetime of the process.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog() {
    _exercises.addAll([
      Exercise(name: 'Bench Press', sets: [
        const WorkoutSet(reps: 8, weight: 60),
        const WorkoutSet(reps: 6, weight: 65),
        const WorkoutSet(reps: 5, weight: 70),
      ]),
      Exercise(name: 'Pull-up', sets: [
        WorkoutSet(reps: 10),
        WorkoutSet(reps: 8),
        WorkoutSet(reps: 6),
      ]),
      Exercise(name: 'Squat'),
    ]);
  }

  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets =>
      _exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get totalReps => _exercises.fold(0, (sum, e) => sum + e.totalReps);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(int index) {
    if (index < 0 || index >= _exercises.length) return;
    _exercises.removeAt(index);
    notifyListeners();
  }

  void addSet(int exerciseIndex, {required int reps, double weight = 0}) {
    if (reps <= 0) return;
    _exercises[exerciseIndex].sets.add(WorkoutSet(reps: reps, weight: weight));
    notifyListeners();
  }

  void removeSet(int exerciseIndex, int setIndex) {
    final sets = _exercises[exerciseIndex].sets;
    if (setIndex < 0 || setIndex >= sets.length) return;
    sets.removeAt(setIndex);
    notifyListeners();
  }

  /// +1 rep on an existing set — handy for quick logging between sets.
  void bumpReps(int exerciseIndex, int setIndex) {
    final sets = _exercises[exerciseIndex].sets;
    if (setIndex < 0 || setIndex >= sets.length) return;
    final s = sets[setIndex];
    sets[setIndex] = s.copyWith(reps: s.reps + 1);
    notifyListeners();
  }
}
