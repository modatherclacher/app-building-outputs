import 'package:flutter/material.dart';

import 'models.dart';
import 'workout_store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WorkoutStore _store = WorkoutStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _AddExerciseDialog(),
    );
    if (result != null) {
      _store.addExercise(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: [
              if (!_store.isEmpty)
                PopupMenuButton<String>(
                  tooltip: 'Workout options',
                  onSelected: (value) {
                    if (value == 'reset') {
                      _store.resetProgress();
                    } else if (value == 'clear') {
                      _store.clearAll();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(
                      value: 'reset',
                      child: Text('Reset progress'),
                    ),
                    PopupMenuItem<String>(
                      value: 'clear',
                      child: Text('Clear workout'),
                    ),
                  ],
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addExercise,
            icon: const Icon(Icons.add),
            label: const Text('Exercise'),
          ),
          body: _store.isEmpty
              ? _EmptyState(onAdd: _addExercise)
              : _buildList(),
        );
      },
    );
  }

  Widget _buildList() {
    final exercises = _store.exercises;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: exercises.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _SummaryCard(store: _store);
        }
        final exercise = exercises[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ExerciseCard(
            store: _store,
            exercise: exercise,
            onAddSet: () => _store.addSet(exercise.id),
            onRemove: () => _store.removeExercise(exercise.id),
          ),
        );
      },
    );
  }
}

class _AddExerciseDialog extends StatefulWidget {
  const _AddExerciseDialog();

  @override
  State<_AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<_AddExerciseDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add exercise'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Exercise name',
          hintText: 'e.g. Bench press',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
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
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fitness_center, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Log your first exercise, then track each set and rep.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Stat(label: 'Sets', value: '${store.completedSets}/${store.totalSets}'),
          _Stat(label: 'Reps', value: '${store.totalReps}'),
          _Stat(label: 'Exercises', value: '${store.exercises.length}'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.store,
    required this.exercise,
    required this.onAddSet,
    required this.onRemove,
  });

  final WorkoutStore store;
  final Exercise exercise;
  final VoidCallback onAddSet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: Text(exercise.name, style: theme.textTheme.titleMedium),
              subtitle: Text(
                '${exercise.sets.length} sets · ${exercise.totalReps} reps',
              ),
              trailing: IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove exercise',
              ),
            ),
            for (var i = 0; i < exercise.sets.length; i++)
              _SetRow(
                store: store,
                exercise: exercise,
                index: i,
              ),
            Align(
              alignment: Alignment.centerLeft,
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
    required this.store,
    required this.exercise,
    required this.index,
  });

  final WorkoutStore store;
  final Exercise exercise;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final set = exercise.sets[index];
    final completed = set.completed;
    final textStyle = theme.textTheme.bodyLarge?.copyWith(
      color: completed ? theme.colorScheme.onSurfaceVariant : null,
      decoration: completed ? TextDecoration.lineThrough : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          Checkbox(
            value: completed,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: (_) => store.toggleSet(exercise.id, index),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text('Set ${index + 1}', style: textStyle),
          ),
          _RepsStepper(
            reps: set.reps,
            onDecrease: () => store.changeReps(exercise.id, index, -1),
            onIncrease: () => store.changeReps(exercise.id, index, 1),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: exercise.sets.length > 1
                ? () => store.removeSet(exercise.id, index)
                : null,
            icon: const Icon(Icons.close, size: 20),
            tooltip: 'Remove set',
          ),
        ],
      ),
    );
  }
}

class _RepsStepper extends StatelessWidget {
  const _RepsStepper({
    required this.reps,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int reps;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove,
            tooltip: 'Decrease reps',
            onPressed: onDecrease,
          ),
          SizedBox(
            width: 52,
            child: Text(
              '$reps reps',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge,
            ),
          ),
          _StepButton(
            icon: Icons.add,
            tooltip: 'Increase reps',
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      padding: EdgeInsets.zero,
    );
  }
}
