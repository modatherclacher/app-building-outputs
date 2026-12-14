class WorkoutSet {
  WorkoutSet({
    required this.id,
    this.weight = 20,
    this.reps = 10,
    this.completed = false,
  });

  final String id;
  double weight;
  int reps;
  bool completed;
}

class ExerciseLog {
  ExerciseLog({
    required this.id,
    required this.name,
    List<WorkoutSet>? sets,
  }) : sets = sets ?? <WorkoutSet>[];

  final String id;
  final String name;
  final List<WorkoutSet> sets;

  int get completedSets => sets.where((set) => set.completed).length;

  double get volume => sets
      .where((set) => set.completed)
      .fold(0.0, (sum, set) => sum + set.weight * set.reps);
}

class WorkoutSession {
  WorkoutSession({
    required this.id,
    required this.name,
    required this.startedAt,
    this.finishedAt,
    List<ExerciseLog>? exercises,
  }) : exercises = exercises ?? <ExerciseLog>[];

  final String id;
  final String name;
  final DateTime startedAt;
  DateTime? finishedAt;
  final List<ExerciseLog> exercises;

  int get totalSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);

  double get volume =>
      exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);

  bool get isFinished => finishedAt != null;
}
