import 'package:flutter/material.dart';

import 'format.dart';
import 'models.dart';
import 'session_summary_card.dart';
import 'workout_store.dart';

class HistoryDetailScreen extends StatelessWidget {
  const HistoryDetailScreen({
    super.key,
    required this.store,
    required this.session,
  });

  final WorkoutStore store;
  final WorkoutSession session;

  Future<void> _deleteWorkout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete workout?'),
          content: Text(
            '"${session.name}" will be removed from your history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    store.deleteSession(session.id);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(session.name),
        actions: <Widget>[
          IconButton(
            tooltip: 'Delete workout',
            onPressed: () => _deleteWorkout(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          SessionSummaryCard(session: session),
          const SizedBox(height: 16),
          Text(
            'Exercises',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final ExerciseLog exercise in session.exercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _HistoryExerciseCard(exercise: exercise),
            ),
        ],
      ),
    );
  }
}

class _HistoryExerciseCard extends StatelessWidget {
  const _HistoryExerciseCard({required this.exercise});

  final ExerciseLog exercise;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    exercise.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '${exercise.completedSets}/${exercise.sets.length} sets',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
            if (exercise.sets.isNotEmpty) const Divider(),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'No sets logged',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              )
            else
              for (int i = 0; i < exercise.sets.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 48,
                        child: Text(
                          'Set ${i + 1}',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${formatWeight(exercise.sets[i].weight)} kg × '
                          '${exercise.sets[i].reps} reps',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Icon(
                        exercise.sets[i].completed
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 18,
                        color: exercise.sets[i].completed
                            ? colors.primary
                            : colors.outline,
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
