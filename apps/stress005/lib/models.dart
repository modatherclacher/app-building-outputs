import 'package:flutter/foundation.dart';

@immutable
class SetEntry {
  final String id;
  final int reps;
  final double weightKg;
  final bool done;

  const SetEntry({
    required this.id,
    required this.reps,
    required this.weightKg,
    this.done = false,
  });

  SetEntry copyWith({bool? done, int? reps, double? weightKg}) => SetEntry(
        id: id,
        reps: reps ?? this.reps,
        weightKg: weightKg ?? this.weightKg,
        done: done ?? this.done,
      );
}

@immutable
class Exercise {
  final String id;
  final String name;
  final List<SetEntry> sets;

  const Exercise({required this.id, required this.name, required this.sets});

  bool get allDone => sets.isNotEmpty && sets.every((s) => s.done);
  int get doneCount => sets.where((s) => s.done).length;

  Exercise copyWith({String? name, List<SetEntry>? sets}) => Exercise(
        id: id,
        name: name ?? this.name,
        sets: sets ?? this.sets,
      );
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);
  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (n, e) => n + e.sets.length);
  int get doneSets => _exercises
      .fold(0, (n, e) => n + e.sets.where((s) => s.done).length);
  double get progress => totalSets == 0 ? 0 : doneSets / totalSets;
  double get totalVolumeKg => _exercises.fold(
      0,
      (sum, e) => sum + e.sets.fold(0.0, (s, set) => s + set.weightKg * set.reps));

  void addExercise(String name, int setCount, int reps, double weightKg) {
    _exercises.add(Exercise(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      sets: List.generate(
        setCount,
        (i) => SetEntry(
          id: '$i-${DateTime.now().microsecondsSinceEpoch}',
          reps: reps,
          weightKg: weightKg,
        ),
      ),
    ));
    notifyListeners();
  }

  void addSetToExercise(String exerciseId) {
    final exercise = _find(exerciseId);
    if (exercise == null) return;
    final template = exercise.sets.isNotEmpty ? exercise.sets.last : null;
    final newSet = SetEntry(
      id: '${exercise.sets.length}-${DateTime.now().microsecondsSinceEpoch}',
      reps: template?.reps ?? 8,
      weightKg: template?.weightKg ?? 20,
    );
    _replace(exerciseId, exercise.copyWith(sets: [...exercise.sets, newSet]));
  }

  void toggleSet(String exerciseId, String setId) {
    final exercise = _find(exerciseId);
    if (exercise == null) return;
    final sets = exercise.sets
        .map((s) => s.id == setId ? s.copyWith(done: !s.done) : s)
        .toList();
    _replace(exerciseId, exercise.copyWith(sets: sets));
  }

  void removeExercise(String exerciseId) {
    _exercises.removeWhere((e) => e.id == exerciseId);
    notifyListeners();
  }

  Exercise? _find(String id) =>
      _exercises.where((e) => e.id == id).firstOrNull;

  void _replace(String id, Exercise updated) {
    final index = _exercises.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _exercises[index] = updated;
    notifyListeners();
  }
}

extension FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
