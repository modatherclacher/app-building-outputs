import 'package:flutter/foundation.dart';

class ExerciseDraft {
  const ExerciseDraft({
    required this.name,
    required this.sets,
    required this.reps,
  });

  final String name;
  final int sets;
  final int reps;
}

class ExerciseEntry {
  ExerciseEntry({
    required this.name,
    required this.sets,
    required this.reps,
  }) : completedSets = List<bool>.filled(sets, false);

  String name;
  int sets;
  int reps;
  final List<bool> completedSets;

  int get completedSetCount => completedSets.where((done) => done).length;

  bool get isComplete =>
      completedSets.isNotEmpty && completedSets.every((done) => done);

  void toggleSet(int index) {
    if (index < 0 || index >= completedSets.length) {
      return;
    }
    completedSets[index] = !completedSets[index];
  }

  void update({required String name, required int sets, required int reps}) {
    this.name = name;

    if (sets > this.sets) {
      completedSets.addAll(List<bool>.filled(sets - this.sets, false));
    } else if (sets < this.sets) {
      completedSets.removeRange(sets, completedSets.length);
    }

    this.sets = sets;
    this.reps = reps;
  }

  void resetProgress() {
    for (var i = 0; i < completedSets.length; i++) {
      completedSets[i] = false;
    }
  }
}

class WorkoutLog extends ChangeNotifier {
  final List<ExerciseEntry> _entries = <ExerciseEntry>[];

  List<ExerciseEntry> get entries => List<ExerciseEntry>.unmodifiable(_entries);

  int get totalSets =>
      _entries.fold(0, (total, entry) => total + entry.sets);

  int get completedSets =>
      _entries.fold(0, (total, entry) => total + entry.completedSetCount);

  int get totalReps =>
      _entries.fold(0, (total, entry) => total + entry.sets * entry.reps);

  int get completedReps => _entries.fold(
        0,
        (total, entry) => total + entry.completedSetCount * entry.reps,
      );

  bool get hasCompletedSets => completedSets > 0;

  double get progress => totalReps == 0 ? 0 : completedReps / totalReps;

  void addExercise(ExerciseDraft draft) {
    _entries.insert(
      0,
      ExerciseEntry(name: draft.name, sets: draft.sets, reps: draft.reps),
    );
    notifyListeners();
  }

  void updateExercise(ExerciseEntry entry, ExerciseDraft draft) {
    entry.update(name: draft.name, sets: draft.sets, reps: draft.reps);
    notifyListeners();
  }

  void removeExercise(ExerciseEntry entry) {
    _entries.remove(entry);
    notifyListeners();
  }

  void insertExercise(int index, ExerciseEntry entry) {
    final safeIndex = index < 0
        ? 0
        : (index > _entries.length ? _entries.length : index);
    _entries.insert(safeIndex, entry);
    notifyListeners();
  }

  void toggleSet(ExerciseEntry entry, int setIndex) {
    entry.toggleSet(setIndex);
    notifyListeners();
  }

  void resetCompletedSets() {
    for (final entry in _entries) {
      entry.resetProgress();
    }
    notifyListeners();
  }

  void clear() {
    _entries.clear();
    notifyListeners();
  }
}
