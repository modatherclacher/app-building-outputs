class WorkoutSet {
  WorkoutSet({this.reps = 10, this.completed = false});

  int reps;
  bool completed;
}

class Exercise {
  Exercise({required this.id, required this.name, List<WorkoutSet>? sets})
    : sets = sets ?? <WorkoutSet>[WorkoutSet()];

  final String id;
  String name;
  final List<WorkoutSet> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);
  int get completedSets => sets.where((set) => set.completed).length;
  bool get isComplete => sets.isNotEmpty && completedSets == sets.length;
}
