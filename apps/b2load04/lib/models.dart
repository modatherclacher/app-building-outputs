import 'package:flutter/foundation.dart';

String formatWeight(double kg) => kg % 1 == 0 ? kg.toStringAsFixed(0) : kg.toStringAsFixed(1);

@immutable
class SetEntry {
  const SetEntry({
    required this.id,
    required this.weightKg,
    required this.reps,
    this.done = false,
  });

  final String id;
  final double weightKg;
  final int reps;
  final bool done;

  int get volume => (weightKg * reps).round();

  SetEntry copyWith({double? weightKg, int? reps, bool? done}) => SetEntry(
        id: id,
        weightKg: weightKg ?? this.weightKg,
        reps: reps ?? this.reps,
        done: done ?? this.done,
      );
}

@immutable
class Exercise {
  const Exercise({required this.id, required this.name, required this.sets});

  final String id;
  final String name;
  final List<SetEntry> sets;

  int get totalVolume => sets.fold(0, (sum, s) => sum + s.volume);
  int get setsDone => sets.where((s) => s.done).length;

  String get summary {
    if (sets.isEmpty) return 'No sets yet';
    return '${sets.length} sets · $setsDone done · $totalVolume kg volume';
  }
}
