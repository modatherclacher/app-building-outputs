import 'package:flutter/foundation.dart';

/// A single set performed for an exercise.
class SetEntry {
  const SetEntry({required this.reps, this.weight = 0});

  final int reps;
  final double weight;

  double get volume => reps * weight;
}

/// One exercise in the session, holding an ordered list of sets.
class ExerciseLog {
  ExerciseLog({required this.id, required this.name, List<SetEntry>? sets})
      : sets = sets ?? <SetEntry>[];

  final String id;
  final String name;
  final List<SetEntry> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  double get volume => sets.fold(0.0, (sum, set) => sum + set.volume);
}

/// In-memory workout session. Notifies listeners on every mutation.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog({bool seed = true}) {
    if (seed) {
      _exercises.addAll([
        ExerciseLog(
          id: 'seed-bench',
          name: 'Bench Press',
          sets: const [
            SetEntry(reps: 10, weight: 40),
            SetEntry(reps: 8, weight: 50),
            SetEntry(reps: 8, weight: 50),
          ],
        ),
        ExerciseLog(
          id: 'seed-squat',
          name: 'Squat',
          sets: const [
            SetEntry(reps: 10, weight: 60),
            SetEntry(reps: 8, weight: 70),
          ],
        ),
        ExerciseLog(
          id: 'seed-pullup',
          name: 'Pull-up',
          sets: const [SetEntry(reps: 6), SetEntry(reps: 5)],
        ),
      ]);
    }
  }

  final List<ExerciseLog> _exercises = <ExerciseLog>[];

  List<ExerciseLog> get exercises => List.unmodifiable(_exercises);

  int get exerciseCount => _exercises.length;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get totalReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get totalVolume =>
      _exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);

  ExerciseLog? _find(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(
      ExerciseLog(
        id: 'ex-${DateTime.now().microsecondsSinceEpoch}-${_exercises.length}',
        name: trimmed,
      ),
    );
    notifyListeners();
  }

  void removeExercise(String id) {
    final before = _exercises.length;
    _exercises.removeWhere((exercise) => exercise.id == id);
    if (_exercises.length != before) notifyListeners();
  }

  void addSet(String exerciseId, int reps, double weight) {
    final exercise = _find(exerciseId);
    if (exercise == null || reps <= 0) return;
    exercise.sets.add(SetEntry(reps: reps, weight: weight < 0 ? 0 : weight));
    notifyListeners();
  }

  void removeSetAt(String exerciseId, int index) {
    final exercise = _find(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void clearAll() {
    if (_exercises.isEmpty) return;
    _exercises.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _exercises.clear();
    super.dispose();
  }
}
