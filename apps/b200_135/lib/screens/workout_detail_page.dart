import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/entry_dialogs.dart';
import '../workout_log.dart';

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({
    super.key,
    required this.log,
    required this.workout,
  });

  final WorkoutLog log;
  final Workout workout;

  Future<void> _addExercise(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const NameDialog(
        title: 'Add exercise',
        hint: 'e.g. Overhead Press',
        icon: Icons.sports_gymnastics,
        actionLabel: 'Add',
      ),
    );
    if (name == null) return;
    log.addExercise(workout, name);
  }

  Future<void> _addSet(BuildContext context, Exercise exercise) async {
    final entry = await showDialog<SetEntry>(
      context: context,
      builder: (_) => SetDialog(setNumber: exercise.sets.length + 1),
    );
    if (entry == null) return;
    log.addSet(workout, exercise, entry.reps, entry.weight);
  }

  void _removeExercise(BuildContext context, Exercise exercise) {
    log.removeExercise(workout, exercise);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed ${exercise.name}')),
    );
  }

  void _removeSet(BuildContext context, Exercise exercise, int index) {
    log.removeSet(workout, exercise, index);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed set ${index + 1}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(workout.name),
            Text(
              formatWorkoutDate(workout.date),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExercise(context),
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          if (workout.exercises.isEmpty) {
            return _EmptyExercises(
              onAdd: () => _addExercise(context),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              _SessionSummary(workout: workout),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Exercises',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              for (final exercise in workout.exercises) ...[
                _ExerciseCard(
                  exercise: exercise,
                  onAddSet: () => _addSet(context, exercise),
                  onRemoveExercise: () => _removeExercise(context, exercise),
                  onRemoveSet: (index) =>
                      _removeSet(context, exercise, index),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SessionSummary extends StatelessWidget {
  const _SessionSummary({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Wrap(
        spacing: 20,
        runSpacing: 12,
        children: [
          _SummaryItem(
            icon: Icons.list_alt,
            value: '${workout.exercises.length}',
            label: 'Exercises',
          ),
          _SummaryItem(
            icon: Icons.layers_outlined,
            value: '${workout.totalSets}',
            label: 'Sets',
          ),
          _SummaryItem(
            icon: Icons.repeat,
            value: '${workout.totalReps}',
            label: 'Reps',
          ),
          _SummaryItem(
            icon: Icons.monitor_weight_outlined,
            value: formatVolume(workout.volume),
            label: 'Volume',
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: scheme.primary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label, style: textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onAddSet,
    required this.onRemoveExercise,
    required this.onRemoveSet,
  });

  final Exercise exercise;
  final VoidCallback onAddSet;
  final VoidCallback onRemoveExercise;
  final ValueChanged<int> onRemoveSet;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(exercise.name, style: textTheme.titleMedium),
                        Text(
                          '${exercise.sets.length} sets · '
                          '${exercise.totalReps} reps',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: onRemoveExercise,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No sets yet. Log your first set below.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var i = 0; i < exercise.sets.length; i++)
                _SetRow(
                  index: i,
                  entry: exercise.sets[i],
                  onRemove: () => onRemoveSet(i),
                ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.entry,
    required this.onRemove,
  });

  final int index;
  final SetEntry entry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('${entry.reps} reps', style: textTheme.bodyLarge),
          ),
          Text(
            entry.weight > 0
                ? '${formatWeight(entry.weight)} kg'
                : 'Bodyweight',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'Remove set',
            visualDensity: VisualDensity.compact,
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_gymnastics, size: 56, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              'No exercises yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add an exercise to start logging sets and reps.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
