import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  WorkoutStore() {
    _seed();
  }

  final List<WorkoutSession> _history = <WorkoutSession>[];
  WorkoutSession? _active;
  int _counter = 0;

  List<WorkoutSession> get history => List<WorkoutSession>.unmodifiable(_history);
  WorkoutSession? get active => _active;
  bool get hasActiveWorkout => _active != null;

  String _nextId(String prefix) => '$prefix-${_counter++}';

  void startWorkout() {
    if (_active != null) {
      return;
    }
    final DateTime now = DateTime.now();
    _active = WorkoutSession(
      id: _nextId('session'),
      name: _workoutName(now),
      startedAt: now,
    );
    notifyListeners();
  }

  void finishWorkout() {
    final WorkoutSession? session = _active;
    if (session == null) {
      return;
    }
    session.finishedAt = DateTime.now();
    _history.insert(0, session);
    _active = null;
    notifyListeners();
  }

  void discardWorkout() {
    if (_active == null) {
      return;
    }
    _active = null;
    notifyListeners();
  }

  void addExercise(String name) {
    final WorkoutSession? session = _active;
    final String trimmed = name.trim();
    if (session == null || trimmed.isEmpty) {
      return;
    }
    session.exercises.add(
      ExerciseLog(id: _nextId('exercise'), name: trimmed),
    );
    notifyListeners();
  }

  void removeExercise(String exerciseId) {
    final WorkoutSession? session = _active;
    if (session == null) {
      return;
    }
    session.exercises.removeWhere((exercise) => exercise.id == exerciseId);
    notifyListeners();
  }

  void addSet(String exerciseId, {required double weight, required int reps}) {
    final ExerciseLog? exercise = _findExercise(exerciseId);
    if (exercise == null) {
      return;
    }
    exercise.sets.add(
      WorkoutSet(
        id: _nextId('set'),
        weight: weight,
        reps: reps,
      ),
    );
    notifyListeners();
  }

  void updateSet(
    String exerciseId,
    String setId, {
    required double weight,
    required int reps,
  }) {
    final WorkoutSet? set = _findSet(exerciseId, setId);
    if (set == null) {
      return;
    }
    set
      ..weight = weight
      ..reps = reps;
    notifyListeners();
  }

  void toggleSet(String exerciseId, String setId) {
    final WorkoutSet? set = _findSet(exerciseId, setId);
    if (set == null) {
      return;
    }
    set.completed = !set.completed;
    notifyListeners();
  }

  void removeSet(String exerciseId, String setId) {
    final ExerciseLog? exercise = _findExercise(exerciseId);
    if (exercise == null) {
      return;
    }
    exercise.sets.removeWhere((set) => set.id == setId);
    notifyListeners();
  }

  void deleteSession(String sessionId) {
    _history.removeWhere((session) => session.id == sessionId);
    notifyListeners();
  }

  ExerciseLog? _findExercise(String exerciseId) {
    final WorkoutSession? session = _active;
    if (session == null) {
      return null;
    }
    for (final ExerciseLog exercise in session.exercises) {
      if (exercise.id == exerciseId) {
        return exercise;
      }
    }
    return null;
  }

  WorkoutSet? _findSet(String exerciseId, String setId) {
    final ExerciseLog? exercise = _findExercise(exerciseId);
    if (exercise == null) {
      return null;
    }
    for (final WorkoutSet set in exercise.sets) {
      if (set.id == setId) {
        return set;
      }
    }
    return null;
  }

  String _workoutName(DateTime now) {
    if (now.hour < 12) {
      return 'Morning Workout';
    }
    if (now.hour < 17) {
      return 'Afternoon Workout';
    }
    return 'Evening Workout';
  }

  void _seed() {
    final DateTime now = DateTime.now();
    final DateTime twoDaysAgo = now.subtract(const Duration(days: 2));
    final DateTime fourDaysAgo = now.subtract(const Duration(days: 4));

    _history.add(
      WorkoutSession(
        id: _nextId('session'),
        name: 'Push Day',
        startedAt: twoDaysAgo,
        finishedAt: twoDaysAgo.add(const Duration(hours: 1, minutes: 5)),
        exercises: <ExerciseLog>[
          ExerciseLog(
            id: _nextId('exercise'),
            name: 'Bench Press',
            sets: <WorkoutSet>[
              WorkoutSet(id: _nextId('set'), weight: 60, reps: 10, completed: true),
              WorkoutSet(id: _nextId('set'), weight: 65, reps: 8, completed: true),
              WorkoutSet(id: _nextId('set'), weight: 65, reps: 7, completed: true),
            ],
          ),
          ExerciseLog(
            id: _nextId('exercise'),
            name: 'Overhead Press',
            sets: <WorkoutSet>[
              WorkoutSet(id: _nextId('set'), weight: 35, reps: 10, completed: true),
              WorkoutSet(id: _nextId('set'), weight: 40, reps: 8, completed: true),
            ],
          ),
        ],
      ),
    );

    _history.add(
      WorkoutSession(
        id: _nextId('session'),
        name: 'Leg Day',
        startedAt: fourDaysAgo,
        finishedAt: fourDaysAgo.add(const Duration(hours: 1, minutes: 20)),
        exercises: <ExerciseLog>[
          ExerciseLog(
            id: _nextId('exercise'),
            name: 'Back Squat',
            sets: <WorkoutSet>[
              WorkoutSet(id: _nextId('set'), weight: 80, reps: 8, completed: true),
              WorkoutSet(id: _nextId('set'), weight: 90, reps: 6, completed: true),
              WorkoutSet(id: _nextId('set'), weight: 90, reps: 6, completed: true),
            ],
          ),
          ExerciseLog(
            id: _nextId('exercise'),
            name: 'Romanian Deadlift',
            sets: <WorkoutSet>[
              WorkoutSet(id: _nextId('set'), weight: 70, reps: 10, completed: true),
              WorkoutSet(id: _nextId('set'), weight: 70, reps: 10, completed: true),
            ],
          ),
        ],
      ),
    );

    _active = WorkoutSession(
      id: _nextId('session'),
      name: 'Pull Day',
      startedAt: now.subtract(const Duration(minutes: 26)),
      exercises: <ExerciseLog>[
        ExerciseLog(
          id: _nextId('exercise'),
          name: 'Deadlift',
          sets: <WorkoutSet>[
            WorkoutSet(id: _nextId('set'), weight: 100, reps: 5, completed: true),
            WorkoutSet(id: _nextId('set'), weight: 110, reps: 5, completed: true),
            WorkoutSet(id: _nextId('set'), weight: 120, reps: 3),
          ],
        ),
        ExerciseLog(
          id: _nextId('exercise'),
          name: 'Barbell Row',
          sets: <WorkoutSet>[
            WorkoutSet(id: _nextId('set'), weight: 50, reps: 10, completed: true),
            WorkoutSet(id: _nextId('set'), weight: 55, reps: 8),
          ],
        ),
      ],
    );
  }
}
