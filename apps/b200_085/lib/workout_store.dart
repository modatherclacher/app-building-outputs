import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  WorkoutStore() {
    _seed();
  }

  final List<Workout> _workouts = <Workout>[];
  int _idCounter = 0;

  List<Workout> get workouts => List<Workout>.unmodifiable(_workouts);

  int get totalWorkouts => _workouts.length;

  int get totalSets =>
      _workouts.fold(0, (sum, workout) => sum + workout.totalSets);

  int get totalReps =>
      _workouts.fold(0, (sum, workout) => sum + workout.totalReps);

  double get totalVolume =>
      _workouts.fold(0.0, (sum, workout) => sum + workout.totalVolume);

  String _nextId() => 'id_${_idCounter++}';

  Workout addWorkout(
    String name, {
    DateTime? date,
    List<Exercise>? exercises,
  }) {
    final trimmed = name.trim();
    final workout = Workout(
      id: _nextId(),
      name: trimmed.isEmpty ? 'Workout' : trimmed,
      date: date ?? DateTime.now(),
      exercises: exercises,
    );
    _workouts.insert(0, workout);
    notifyListeners();
    return workout;
  }

  void removeWorkout(Workout workout) {
    _workouts.removeWhere((item) => item.id == workout.id);
    notifyListeners();
  }

  void addExercise(
    Workout workout, {
    required String name,
    required int sets,
    required int reps,
    double weight = 0,
  }) {
    workout.exercises.add(
      Exercise(
        id: _nextId(),
        name: name.trim(),
        sets: sets,
        reps: reps,
        weight: weight,
      ),
    );
    notifyListeners();
  }

  void removeExercise(Workout workout, Exercise exercise) {
    workout.exercises.removeWhere((item) => item.id == exercise.id);
    notifyListeners();
  }

  void toggleSet(Exercise exercise, int index) {
    exercise.toggleSet(index);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();

    addWorkout(
      'Push Day',
      date: now.subtract(const Duration(hours: 3)),
      exercises: <Exercise>[
        Exercise(
          id: _nextId(),
          name: 'Bench Press',
          sets: 4,
          reps: 8,
          weight: 60,
          completed: <bool>[true, true, false, false],
        ),
        Exercise(
          id: _nextId(),
          name: 'Overhead Press',
          sets: 3,
          reps: 10,
          weight: 35,
          completed: <bool>[true, false, false],
        ),
        Exercise(
          id: _nextId(),
          name: 'Cable Fly',
          sets: 3,
          reps: 12,
          weight: 15,
        ),
      ],
    );

    addWorkout(
      'Leg Day',
      date: now.subtract(const Duration(days: 2)),
      exercises: <Exercise>[
        Exercise(
          id: _nextId(),
          name: 'Back Squat',
          sets: 5,
          reps: 5,
          weight: 90,
        ),
        Exercise(
          id: _nextId(),
          name: 'Romanian Deadlift',
          sets: 3,
          reps: 8,
          weight: 70,
        ),
        Exercise(
          id: _nextId(),
          name: 'Calf Raise',
          sets: 4,
          reps: 15,
          weight: 40,
        ),
      ],
    );
  }
}
