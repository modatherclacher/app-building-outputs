import 'package:flutter/foundation.dart';

import 'exercise.dart';

class WorkoutStore extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 1;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final id = _nextId.toString();
    _nextId++;
    _exercises.add(Exercise(id: id, name: trimmed, sets: []));
    notifyListeners();
  }

  void removeExercise(String exerciseId) {
    _exercises.removeWhere((exercise) => exercise.id == exerciseId);
    notifyListeners();
  }

  void addSet(String exerciseId, {required int reps, double? weight}) {
    final index = _indexOf(exerciseId);
    if (index == -1) return;
    final exercise = _exercises[index];
    _exercises[index] = exercise.copyWith(
      sets: [...exercise.sets, ExerciseSet(reps: reps, weight: weight)],
    );
    notifyListeners();
  }

  void removeSet(String exerciseId, int setIndex) {
    final index = _indexOf(exerciseId);
    if (index == -1) return;
    final exercise = _exercises[index];
    if (setIndex < 0 || setIndex >= exercise.sets.length) return;
    final sets = [...exercise.sets]..removeAt(setIndex);
    _exercises[index] = exercise.copyWith(sets: sets);
    notifyListeners();
  }

  void toggleSet(String exerciseId, int setIndex) {
    final index = _indexOf(exerciseId);
    if (index == -1) return;
    final exercise = _exercises[index];
    if (setIndex < 0 || setIndex >= exercise.sets.length) return;
    final workoutSet = exercise.sets[setIndex];
    final sets = [...exercise.sets];
    sets[setIndex] = workoutSet.copyWith(done: !workoutSet.done);
    _exercises[index] = exercise.copyWith(sets: sets);
    notifyListeners();
  }

  int _indexOf(String exerciseId) =>
      _exercises.indexWhere((exercise) => exercise.id == exerciseId);
}
