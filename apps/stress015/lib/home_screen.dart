import 'package:flutter/material.dart';

import 'exercise_screen.dart';
import 'workout_log.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Log')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addExercise(context),
        tooltip: 'Add exercise',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final exercises = log.exercises;
          if (exercises.isEmpty) {
            return const _EmptyState();
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
            itemCount: exercises.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return Dismissible(
                key: ValueKey(exercise.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Theme.of(context).colorScheme.error,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: Icon(
                    Icons.delete,
                    color: Theme.of(context).colorScheme.onError,
                  ),
                ),
                onDismissed: (_) => log.removeExercise(exercise.id),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.fitness_center),
                    title: Text(exercise.name),
                    subtitle: Text(exercise.progressLabel),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ExerciseScreen(
                          log: log,
                          exerciseId: exercise.id,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _addExercise(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New exercise'),
        content: TextField(
          autofocus: true,
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Exercise name',
            hintText: 'e.g. Bench Press',
          ),
          onSubmitted: (_) => Navigator.of(dialogContext).pop(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              log.addExercise(controller.text);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.fitness_center, size: 64, color: colors.outline),
          const SizedBox(height: 12),
          Text(
            'No exercises yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap + to add your first exercise.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
