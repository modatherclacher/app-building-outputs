import 'package:flutter/foundation.dart';

@immutable
class ExerciseSet {
  const ExerciseSet({required this.reps, this.weight, this.done = false});

  final int reps;
  final double? weight;
  final bool done;

  ExerciseSet copyWith({int? reps, bool? done}) {
    return ExerciseSet(
      reps: reps ?? this.reps,
      weight: weight,
      done: done ?? this.done,
    );
  }
}

@immutable
class Exercise {
  const Exercise({required this.id, required this.name, required this.sets});

  final String id;
  final String name;
  final List<ExerciseSet> sets;

  int get completedSets => sets.where((s) => s.done).length;

  Exercise copyWith({List<ExerciseSet>? sets}) {
    return Exercise(id: id, name: name, sets: sets ?? this.sets);
  }
}
