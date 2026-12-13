import 'package:flutter/foundation.dart';

class ExerciseSet {
  ExerciseSet({required this.reps, this.weightKg});

  final int reps;
  final double? weightKg;

  String get label {
    final weight = weightKg;
    if (weight == null) return '$reps reps';
    final shown = weight % 1 == 0 ? weight.toStringAsFixed(0) : '$weight';
    return '$reps reps @ $shown kg';
  }
}

class Exercise {
  Exercise({required this.name, List<ExerciseSet>? sets}) : sets = sets ?? [];

  final String name;
  final List<ExerciseSet> sets;

  int get totalReps => sets.fold(0, (total, set) => total + set.reps);
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  int get totalReps =>
      _exercises.fold(0, (total, exercise) => total + exercise.totalReps);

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

  void addSet(int exerciseIndex, {required int reps, double? weightKg}) {
    if (reps <= 0) return;
    if (exerciseIndex < 0 || exerciseIndex >= _exercises.length) return;
    _exercises[exerciseIndex]
        .sets
        .add(ExerciseSet(reps: reps, weightKg: weightKg));
    notifyListeners();
  }

  void removeSet(int exerciseIndex, int setIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _exercises.length) return;
    final sets = _exercises[exerciseIndex].sets;
    if (setIndex < 0 || setIndex >= sets.length) return;
    sets.removeAt(setIndex);
    notifyListeners();
  }
}
