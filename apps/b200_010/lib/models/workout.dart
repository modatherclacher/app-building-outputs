class ExerciseSet {
  final int reps;
  final double weight;

  const ExerciseSet({required this.reps, required this.weight});

  double get volume => reps * weight;
}

class Exercise {
  final String name;
  final List<ExerciseSet> sets;

  Exercise({required this.name, required this.sets});

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  double get volume => sets.fold(0.0, (sum, set) => sum + set.volume);
}

class Workout {
  final String id;
  final String title;
  final DateTime date;
  final List<Exercise> exercises;

  Workout({
    required this.id,
    required this.title,
    required this.date,
    required this.exercises,
  });

  int get totalSets => exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get totalReps => exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get volume => exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);
}
