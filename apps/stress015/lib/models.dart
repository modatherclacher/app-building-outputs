import 'package:flutter/foundation.dart';

/// A single logged set for an exercise: reps, optional weight, done flag.
@immutable
class ExerciseSet {
  const ExerciseSet({
    required this.id,
    required this.reps,
    this.weightKg,
    this.done = false,
  });

  final String id;
  final int reps;
  final double? weightKg;
  final bool done;

  String get label {
    final weight = weightKg;
    final weightPart = weight == null
        ? ''
        : ' × ${weight == weight.roundToDouble() ? weight.toInt() : weight} kg';
    return '$reps reps$weightPart';
  }

  ExerciseSet copyWith({bool? done}) => ExerciseSet(
        id: id,
        reps: reps,
        weightKg: weightKg,
        done: done ?? this.done,
      );
}

/// An exercise with its logged sets.
@immutable
class Exercise {
  const Exercise({required this.id, required this.name, this.sets = const []});

  final String id;
  final String name;
  final List<ExerciseSet> sets;

  int get doneCount => sets.where((set) => set.done).length;

  String get progressLabel =>
      sets.isEmpty ? 'No sets yet' : '${doneCount}/${sets.length} sets done';

  Exercise copyWith({List<ExerciseSet>? sets}) =>
      Exercise(id: id, name: name, sets: sets ?? this.sets);
}
