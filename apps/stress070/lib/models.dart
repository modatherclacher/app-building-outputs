/// Data model for the workout log.
///
/// A log is a list of [Exercise]s; every exercise holds an ordered list of
/// [WorkoutSet]s. Each set records reps and an optional weight in kilograms
/// (0 means bodyweight).
library;

import 'package:flutter/foundation.dart';

@immutable
class WorkoutSet {
  const WorkoutSet({required this.reps, this.weight = 0});

  /// Number of repetitions performed in the set.
  final int reps;

  /// Weight lifted in kg; 0 means bodyweight / unweighted.
  final double weight;

  WorkoutSet copyWith({int? reps, double? weight}) =>
      WorkoutSet(reps: reps ?? this.reps, weight: weight ?? this.weight);

  String get weightLabel =>
      weight > 0 ? '${_fmt(weight)} kg' : 'bodyweight';

  static String _fmt(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);
}

@immutable
class Exercise {
  Exercise({required this.name, List<WorkoutSet>? sets})
      : sets = List.of(sets ?? const <WorkoutSet>[]);

  final String name;
  final List<WorkoutSet> sets;

  /// Total reps performed across all sets.
  int get totalReps => sets.fold(0, (sum, s) => sum + s.reps);

  /// Heaviest weight used in any set of this exercise.
  double get topWeight =>
      sets.fold(0, (max, s) => s.weight > max ? s.weight : max);
}
