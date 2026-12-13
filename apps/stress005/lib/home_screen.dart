import 'package:flutter/material.dart';
import 'add_exercise_screen.dart';
import 'models.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏋️ Workout Log'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: AnimatedBuilder(
        animation: log,
        builder: (context, _) {
          if (log.isEmpty) {
            return _EmptyState(onAdd: () => _openAddSheet(context));
          }
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _SummaryCard(log: log)),
              SliverList.builder(
                itemCount: log.exercises.length,
                itemBuilder: (context, index) =>
                    _ExerciseCard(log: log, exercise: log.exercises[index]),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          );
        },
      ),
    );
  }

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddExerciseSheet(log: log),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Today', style: theme.textTheme.titleMedium),
                Text(
                  '${log.doneSets}/${log.totalSets} sets',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: log.progress, minHeight: 10),
            ),
            const SizedBox(height: 8),
            Text(
              'Volume: ${log.totalVolumeKg.toStringAsFixed(0)} kg',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.log, required this.exercise});

  final WorkoutLog log;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Column(
          children: [
            Row(
              children: [
                if (exercise.allDone)
                  Icon(Icons.check_circle, color: colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${exercise.doneCount}/${exercise.sets.length}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => log.removeExercise(exercise.id),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final set in exercise.sets)
                  FilterChip(
                    selected: set.done,
                    label: Text(
                      '${set.reps}× · ${set.weightKg.toStringAsFixed(0)} kg',
                      style: set.done
                          ? TextStyle(
                              color: colorScheme.onPrimaryContainer,
                              decoration: TextDecoration.lineThrough,
                            )
                          : null,
                    ),
                    onSelected: (_) => log.toggleSet(exercise.id, set.id),
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => log.addSetToExercise(exercise.id),
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('💪', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 12),
          Text('No exercises yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Log your sets and reps to get started.',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add first exercise'),
          ),
        ],
      ),
    );
  }
}
