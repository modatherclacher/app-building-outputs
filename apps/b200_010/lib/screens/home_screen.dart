import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../state/workout_log.dart';
import '../utils/formatters.dart';
import 'add_workout_screen.dart';
import 'workout_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final WorkoutLog log;

  const HomeScreen({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AddWorkoutScreen(log: log),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Log workout'),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          if (log.workouts.isEmpty) {
            return _EmptyState(log: log);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
            children: [
              _SummaryCard(log: log),
              const SizedBox(height: 24),
              Text(
                'Recent sessions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              for (final workout in log.workouts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _WorkoutCard(log: log, workout: workout),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final WorkoutLog log;

  const _SummaryCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fitness_center, color: scheme.onPrimaryContainer),
              const SizedBox(width: 8),
              Text(
                'Your training totals',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _Stat(label: 'Sessions', value: '${log.totalWorkouts}'),
              _Stat(label: 'Sets', value: '${log.totalSets}'),
              _Stat(label: 'Reps', value: '${log.totalReps}'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Total volume ${formatVolume(log.totalVolume)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final WorkoutLog log;
  final Workout workout;

  const _WorkoutCard({required this.log, required this.workout});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          child: Icon(Icons.fitness_center, color: scheme.onSecondaryContainer),
        ),
        title: Text(
          workout.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${formatDate(workout.date)}\n'
            '${workout.exercises.length} exercises · '
            '${workout.totalSets} sets · ${workout.totalReps} reps',
          ),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WorkoutDetailScreen(log: log, workout: workout),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final WorkoutLog log;

  const _EmptyState({required this.log});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.monitor_heart_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No workouts yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Log your first session and start tracking sets and reps.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AddWorkoutScreen(log: log),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Log workout'),
            ),
          ],
        ),
      ),
    );
  }
}
