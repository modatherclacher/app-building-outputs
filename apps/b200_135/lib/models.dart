class SetEntry {
  SetEntry({required this.reps, this.weight = 0});

  final int reps;
  final double weight;

  double get volume => reps * weight;
}

class Exercise {
  Exercise({required this.name, List<SetEntry>? sets}) : sets = sets ?? [];

  final String name;
  final List<SetEntry> sets;

  int get totalReps => sets.fold(0, (sum, entry) => sum + entry.reps);

  double get volume => sets.fold(0, (sum, entry) => sum + entry.volume);
}

class Workout {
  Workout({
    required this.id,
    required this.name,
    required this.date,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? [];

  final int id;
  final String name;
  final DateTime date;
  final List<Exercise> exercises;

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get totalReps => exercises.fold(0, (sum, e) => sum + e.totalReps);

  double get volume => exercises.fold(0, (sum, e) => sum + e.volume);
}

const _monthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatWorkoutDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  final base = '${_monthNames[date.month - 1]} ${date.day}';
  return date.year == now.year ? base : '$base, ${date.year}';
}

String formatWeight(double weight) {
  if (weight == weight.roundToDouble()) return weight.toStringAsFixed(0);
  return weight.toStringAsFixed(1);
}

String formatVolume(double volume) {
  if (volume == 0) return 'Bodyweight';
  if (volume >= 1000) return '${(volume / 1000).toStringAsFixed(1)}k kg';
  return '${formatWeight(volume)} kg';
}
