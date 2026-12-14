import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog() {
    _seed();
  }

  final List<Workout> _workouts = <Workout>[];
  int _nextId = 1;

  List<Workout> get workouts => List.unmodifiable(_workouts);

  int get totalSets => _workouts.fold(0, (sum, w) => sum + w.totalSets);

  int get totalReps => _workouts.fold(0, (sum, w) => sum + w.totalReps);

  int get totalExercises =>
      _workouts.fold(0, (sum, w) => sum + w.exercises.length);

  void addWorkout(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    _workouts.insert(
      0,
      Workout(
        id: _nextId++,
        name: trimmed,
        date: DateTime(now.year, now.month, now.day),
      ),
    );
    notifyListeners();
  }

  void removeWorkout(Workout workout) {
    _workouts.removeWhere((w) => w.id == workout.id);
    notifyListeners();
  }

  void addExercise(Workout workout, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    workout.exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Workout workout, Exercise exercise) {
    workout.exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(Workout workout, Exercise exercise, int reps, double weight) {
    exercise.sets.add(SetEntry(reps: reps, weight: weight));
    notifyListeners();
  }

  void removeSet(Workout workout, Exercise exercise, int index) {
    if (index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _workouts.addAll(<Workout>[
      Workout(
        id: _nextId++,
        name: 'Upper Body Strength',
        date: today,
        exercises: <Exercise>[
          Exercise(
            name: 'Bench Press',
            sets: <SetEntry>[
              SetEntry(reps: 10, weight: 60),
              SetEntry(reps: 8, weight: 65),
              SetEntry(reps: 6, weight: 70),
            ],
          ),
          Exercise(
            name: 'Barbell Row',
            sets: <SetEntry>[
              SetEntry(reps: 12, weight: 40),
              SetEntry(reps: 10, weight: 45),
            ],
          ),
        ],
      ),
      Workout(
        id: _nextId++,
        name: 'Leg Day',
        date: today.subtract(const Duration(days: 2)),
        exercises: <Exercise>[
          Exercise(
            name: 'Back Squat',
            sets: <SetEntry>[
              SetEntry(reps: 8, weight: 80),
              SetEntry(reps: 8, weight: 80),
              SetEntry(reps: 6, weight: 85),
            ],
          ),
          Exercise(
            name: 'Romanian Deadlift',
            sets: <SetEntry>[
              SetEntry(reps: 10, weight: 60),
              SetEntry(reps: 10, weight: 60),
            ],
          ),
        ],
      ),
    ]);
  }
}
