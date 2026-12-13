import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  int _nextId = 0;

  String _nextName(String prefix) => '$prefix${_nextId++}';

  final List<Exercise> _exercises = const [
    Exercise(id: 'seed-bench', name: 'Bench Press', sets: []),
    Exercise(id: 'seed-squat', name: 'Squat', sets: []),
    Exercise(id: 'seed-deadlift', name: 'Deadlift', sets: []),
  ];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  Exercise? byId(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(id: _nextName('ex-'), name: trimmed, sets: const []));
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((exercise) => exercise.id == id);
    notifyListeners();
  }

  void addSet(String exerciseId, {required double weightKg, required int reps}) {
    final index = _exercises.indexWhere((exercise) => exercise.id == exerciseId);
    if (index == -1) return;
    final exercise = _exercises[index];
    _exercises[index] = Exercise(
      id: exercise.id,
      name: exercise.name,
      sets: [
        ...exercise.sets,
        SetEntry(id: _nextName('set-'), weightKg: weightKg, reps: reps),
      ],
    );
    notifyListeners();
  }

  void toggleSet(String exerciseId, String setId) {
    final index = _exercises.indexWhere((exercise) => exercise.id == exerciseId);
    if (index == -1) return;
    final exercise = _exercises[index];
    _exercises[index] = Exercise(
      id: exercise.id,
      name: exercise.name,
      sets: [
        for (final set in exercise.sets)
          if (set.id == setId) set.copyWith(done: !set.done) else set,
      ],
    );
    notifyListeners();
  }

  void removeSet(String exerciseId, String setId) {
    final index = _exercises.indexWhere((exercise) => exercise.id == exerciseId);
    if (index == -1) return;
    final exercise = _exercises[index];
    _exercises[index] = Exercise(
      id: exercise.id,
      name: exercise.name,
      sets: exercise.sets.where((set) => set.id != setId).toList(),
    );
    notifyListeners();
  }
}
