class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weight = 0,
    List<bool>? completed,
  }) : done = List<bool>.generate(
          sets,
          (index) =>
              completed != null && index < completed.length
                  ? completed[index]
                  : false,
        );

  final String id;
  final String name;
  final int sets;
  final int reps;
  final double weight;
  final List<bool> done;

  int get completedSets => done.where((value) => value).length;

  int get totalReps => sets * reps;

  double get volume => totalReps * weight;

  bool get isDone => sets > 0 && completedSets == sets;

  void toggleSet(int index) {
    if (index >= 0 && index < done.length) {
      done[index] = !done[index];
    }
  }
}

class Workout {
  Workout({
    required this.id,
    required this.name,
    required this.date,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? <Exercise>[];

  final String id;
  final String name;
  final DateTime date;
  final List<Exercise> exercises;

  int get totalSets => exercises.fold(0, (sum, item) => sum + item.sets);

  int get completedSets =>
      exercises.fold(0, (sum, item) => sum + item.completedSets);

  int get totalReps => exercises.fold(0, (sum, item) => sum + item.totalReps);

  double get totalVolume =>
      exercises.fold(0.0, (sum, item) => sum + item.volume);

  bool get isFinished =>
      exercises.isNotEmpty && exercises.every((item) => item.isDone);
}
