import 'package:flutter/material.dart';

import 'models.dart';
import 'workout_log.dart';

void main() {
  runApp(const WorkoutLogApp());
}

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = Colors.teal;
    return MaterialApp(
      title: 'Workout Log',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: seed)),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      ),
      themeMode: ThemeMode.system,
      home: const WorkoutHomePage(),
    );
  }
}

class WorkoutHomePage extends StatefulWidget {
  const WorkoutHomePage({super.key});

  @override
  State<WorkoutHomePage> createState() => _WorkoutHomePageState();
}

class _WorkoutHomePageState extends State<WorkoutHomePage> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _promptAddExercise() async {
    final name = await _promptText(
      title: 'New exercise',
      label: 'Exercise name',
      hint: 'e.g. Deadlift',
    );
    if (name != null && name.trim().isNotEmpty) {
      setState(() => _log.addExercise(name));
    }
  }

  Future<void> _promptAddSet(int exerciseIndex) async {
    final result = await showDialog<_SetInput>(
      context: context,
      builder: (context) => const _SetDialog(),
    );
    if (result != null) {
      setState(() => _log.addSet(exerciseIndex, reps: result.reps, weight: result.weight));
    }
  }

  Future<String?> _promptText({
    required String title,
    required String label,
    required String hint,
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: label, hintText: hint),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _log.exercises;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _promptAddExercise,
        icon: const Icon(Icons.fitness_center),
        label: const Text('Exercise'),
      ),
      body: exercises.isEmpty
          ? const Center(
              child: Text('No exercises yet.\nTap "Exercise" to start logging.',
                  textAlign: TextAlign.center),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Stat(label: 'Exercises', value: exercises.length),
                        _Stat(label: 'Sets', value: _log.totalSets),
                        _Stat(label: 'Reps', value: _log.totalReps),
                      ],
                    ),
                  ),
                ),
                for (var i = 0; i < exercises.length; i++)
                  _ExerciseCard(
                    key: ValueKey(exercises[i].name),
                    exercise: exercises[i],
                    onAddSet: () => _promptAddSet(i),
                    onBumpReps: (setIndex) => setState(() => _log.bumpReps(i, setIndex)),
                    onRemoveSet: (setIndex) => setState(() => _log.removeSet(i, setIndex)),
                    onRemoveExercise: () => setState(() => _log.removeExercise(i)),
                  ),
              ],
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$value', style: Theme.of(context).textTheme.headlineSmall),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    super.key,
    required this.exercise,
    required this.onAddSet,
    required this.onBumpReps,
    required this.onRemoveSet,
    required this.onRemoveExercise,
  });

  final Exercise exercise;
  final VoidCallback onAddSet;
  final void Function(int setIndex) onBumpReps;
  final void Function(int setIndex) onRemoveSet;
  final VoidCallback onRemoveExercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: exercise.sets.isNotEmpty,
        title: Text(exercise.name, style: theme.textTheme.titleMedium),
        subtitle: Text(
          '${exercise.sets.length} sets · ${exercise.totalReps} reps'
          '${exercise.topWeight > 0 ? ' · top ${exercise.topWeight.round()} kg' : ''}',
        ),
        children: [
          for (var i = 0; i < exercise.sets.length; i++)
            ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text('${exercise.sets[i].reps} reps'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(exercise.sets[i].weightLabel),
                  IconButton(
                    tooltip: 'Add one rep',
                    icon: const Icon(Icons.add),
                    onPressed: () => onBumpReps(i),
                  ),
                  IconButton(
                    tooltip: 'Delete set',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => onRemoveSet(i),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                FilledButton.tonalIcon(
                  onPressed: onAddSet,
                  icon: const Icon(Icons.add),
                  label: const Text('Add set'),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onRemoveExercise,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SetInput {
  const _SetInput(this.reps, this.weight);

  final int reps;
  final double weight;
}

class _SetDialog extends StatefulWidget {
  const _SetDialog();

  @override
  State<_SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<_SetDialog> {
  late final TextEditingController _reps = TextEditingController(text: '8');
  late final TextEditingController _weight = TextEditingController(text: '0');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _SetInput(int.parse(_reps.text), double.tryParse(_weight.text) ?? 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add set'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _reps,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Reps'),
              validator: (value) =>
                  int.tryParse(value ?? '') == null || int.parse(value!) <= 0
                      ? 'Enter a positive number'
                      : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg, 0 = bodyweight)'),
              validator: (value) =>
                  double.tryParse(value ?? '') == null ? 'Enter a number' : null,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Add set')),
      ],
    );
  }
}
