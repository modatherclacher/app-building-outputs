import 'package:flutter/foundation.dart';

import '../models/workout.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Workout> _workouts = [];

  List<Workout> get workouts => List.unmodifiable(_workouts);

  int get totalWorkouts => _workouts.length;

  int get totalSets => _workouts.fold(0, (sum, workout) => sum + workout.totalSets);

  int get totalReps => _workouts.fold(0, (sum, workout) => sum + workout.totalReps);

  double get totalVolume => _workouts.fold(0.0, (sum, workout) => sum + workout.volume);

  void addWorkout(Workout workout) {
    _workouts.insert(0, workout);
    notifyListeners();
  }

  void removeWorkout(String id) {
    _workouts.removeWhere((workout) => workout.id == id);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    _workouts.addAll([
      Workout(
        id: 'seed-push',
        title: 'Push Day',
        date: now.subtract(const Duration(days: 1)),
        exercises: [
          Exercise(name: 'Bench Press', sets: [
            const ExerciseSet(reps: 8, weight: 60),
            const ExerciseSet(reps: 8, weight: 60),
            const ExerciseSet(reps: 6, weight: 65),
          ]),
          Exercise(name: 'Overhead Press', sets: [
            const ExerciseSet(reps: 10, weight: 30),
            const ExerciseSet(reps: 10, weight: 30),
          ]),
        ],
      ),
      Workout(
        id: 'seed-legs',
        title: 'Leg Day',
        date: now.subtract(const Duration(days: 3)),
        exercises: [
          Exercise(name: 'Back Squat', sets: [
            const ExerciseSet(reps: 5, weight: 90),
            const ExerciseSet(reps: 5, weight: 90),
            const ExerciseSet(reps: 5, weight: 90),
          ]),
          Exercise(name: 'Romanian Deadlift', sets: [
            const ExerciseSet(reps: 8, weight: 70),
            const ExerciseSet(reps: 8, weight: 70),
          ]),
        ],
      ),
    ]);
  }
}
