import 'package:flutter/material.dart';

import 'workout.dart';

void main() {
  runApp(const StressStress020App());
}

class StressStress020App extends StatelessWidget {
  const StressStress020App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress020',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const WorkoutLogPage(),
    );
  }
}

class WorkoutLogPage extends StatefulWidget {
  const WorkoutLogPage({super.key});

  @override
  State<WorkoutLogPage> createState() => _WorkoutLogPageState();
}

class _WorkoutLogPageState extends State<WorkoutLogPage> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _promptForExercise() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _PromptDialog(
        title: 'New exercise',
        label: 'Exercise name',
        hint: 'e.g. Bench press',
      ),
    );
    if (name != null && name.isNotEmpty) {
      _log.addExercise(name);
    }
  }

  Future<void> _promptForSet(int exerciseIndex) async {
    final result = await showDialog<(int, double?)>(
      context: context,
      builder: (context) => _AddSetDialog(
        exerciseName: _log.exercises[exerciseIndex].name,
      ),
    );
    if (result != null) {
      _log.addSet(exerciseIndex, reps: result.$1, weightKg: result.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Log')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _promptForExercise,
        icon: const Icon(Icons.fitness_center),
        label: const Text('Add exercise'),
      ),
      body: AnimatedBuilder(
        animation: _log,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryHeader(log: _log),
              Expanded(
                child: _log.exercises.isEmpty
                    ? _EmptyState(onStart: _promptForExercise)
                    : _ExerciseList(
                        log: _log,
                        onAddSet: _promptForSet,
                        onRemoveExercise: _log.removeExercise,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _StatChip(label: 'exercises', value: '${log.exercises.length}'),
          _StatChip(label: 'sets', value: '${log.totalSets}'),
          _StatChip(label: 'reps', value: '${log.totalReps}'),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$value $label',
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 64, color: scheme.primary),
          const SizedBox(height: 16),
          Text('No exercises yet',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Tap the button below to start\nlogging your sets and reps.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        ],
      ),
    );
  }
}

class _ExerciseList extends StatelessWidget {
  const _ExerciseList({
    required this.log,
    required this.onAddSet,
    required this.onRemoveExercise,
  });

  final WorkoutLog log;
  final void Function(int exerciseIndex) onAddSet;
  final void Function(int exerciseIndex) onRemoveExercise;

  @override
  Widget build(BuildContext context) {
    final exercises = log.exercises;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return _ExerciseCard(
          exercise: exercise,
          onAddSet: () => onAddSet(index),
          onRemoveExercise: () => onRemoveExercise(index),
          onRemoveSet: (setIndex) => log.removeSet(index, setIndex),
        );
      },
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
  final void Function(int setIndex) onRemoveSet;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.fitness_center),
            title: Text(
              exercise.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(
              exercise.sets.isEmpty
                  ? 'No sets yet'
                  : '${exercise.sets.length} set'
                      '${exercise.sets.length == 1 ? '' : 's'}'
                      ' · ${exercise.totalReps} reps',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemoveExercise,
              tooltip: 'Remove exercise',
            ),
          ),
          for (var i = 0; i < exercise.sets.length; i++)
            ListTile(
              dense: true,
              leading: SizedBox(
                width: 48,
                child: Text(
                  'Set ${i + 1}',
                  style: TextStyle(color: scheme.primary),
                ),
              ),
              title: Text(exercise.sets[i].label),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => onRemoveSet(i),
                tooltip: 'Remove set',
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.label,
    required this.hint,
  });

  final String title;
  final String label;
  final String hint;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddSetDialog extends StatefulWidget {
  const _AddSetDialog({required this.exerciseName});

  final String exerciseName;

  @override
  State<_AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<_AddSetDialog> {
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();
  String? _repsError;
  String? _weightError;

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    final reps = int.tryParse(_repsController.text.trim());
    if (reps == null || reps <= 0) {
      setState(() {
        _repsError = 'Enter a positive whole number';
        _weightError = null;
      });
      return;
    }
    final weightText = _weightController.text.trim();
    double? weight;
    if (weightText.isNotEmpty) {
      final parsed = double.tryParse(weightText);
      if (parsed == null || parsed < 0) {
        setState(() {
          _repsError = null;
          _weightError = 'Enter a valid weight';
        });
        return;
      }
      weight = parsed;
    }
    Navigator.of(context).pop((reps, weight));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add set — ${widget.exerciseName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _repsController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Reps',
              errorText: _repsError,
            ),
          ),
          TextField(
            controller: _weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Weight in kg (optional)',
              errorText: _weightError,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add set'),
        ),
      ],
    );
  }
}
