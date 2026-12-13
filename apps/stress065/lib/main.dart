import 'package:flutter/material.dart';

import 'exercise.dart';
import 'workout_store.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress065',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.teal,
      ),
      themeMode: ThemeMode.system,
      home: const WorkoutLogScreen(),
    );
  }
}

class WorkoutLogScreen extends StatefulWidget {
  const WorkoutLogScreen({super.key});

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  final WorkoutStore _store = WorkoutStore();

  Future<void> _addExercise() async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New exercise'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Exercise name',
            hintText: 'Bench press',
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(nameController.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (name != null) {
      _store.addExercise(name);
    }
  }

  Future<void> _addSet(Exercise exercise) async {
    final repsController = TextEditingController();
    final weightController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<(int, double?)>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add set: ${exercise.name}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: repsController,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Reps'),
                validator: (value) {
                  final reps = int.tryParse(value ?? '');
                  if (reps == null || reps <= 0) {
                    return 'Enter a whole number above 0';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Weight in kg (optional)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final weight = double.tryParse(value.trim());
                  if (weight == null || weight < 0) {
                    return 'Enter a valid weight';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop((
                  int.parse(repsController.text.trim()),
                  double.tryParse(weightController.text.trim()),
                ));
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result != null) {
      _store.addSet(exercise.id, reps: result.$1, weight: result.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress065'),
        actions: [
          ListenableBuilder(
            listenable: _store,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_store.completedSets}/${_store.totalSets} sets done',
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final exercises = _store.exercises;
          if (exercises.isEmpty) {
            return const Center(
              child: Text(
                'No exercises yet.\nTap + to log your first one.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return _ExerciseCard(
                exercise: exercise,
                store: _store,
                onAddSet: () => _addSet(exercise),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExercise,
        tooltip: 'Add exercise',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.store,
    required this.onAddSet,
  });

  final Exercise exercise;
  final WorkoutStore store;
  final VoidCallback onAddSet;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Add set',
                  icon: const Icon(Icons.fitness_center),
                  onPressed: onAddSet,
                ),
                IconButton(
                  tooltip: 'Delete exercise',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => store.removeExercise(exercise.id),
                ),
              ],
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'No sets logged yet.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              for (var i = 0; i < exercise.sets.length; i++)
                _SetTile(
                  setIndex: i,
                  workoutSet: exercise.sets[i],
                  onToggle: () => store.toggleSet(exercise.id, i),
                  onRemove: () => store.removeSet(exercise.id, i),
                ),
          ],
        ),
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.setIndex,
    required this.workoutSet,
    required this.onToggle,
    required this.onRemove,
  });

  final int setIndex;
  final ExerciseSet workoutSet;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  String _formatWeight(double weight) {
    if (weight == weight.roundToDouble()) return weight.toStringAsFixed(0);
    return weight.toString();
  }

  @override
  Widget build(BuildContext context) {
    final weight = workoutSet.weight;
    final label = weight == null
        ? '${workoutSet.reps} reps'
        : '${workoutSet.reps} reps @ ${_formatWeight(weight)} kg';
    return CheckboxListTile(
      dense: true,
      value: workoutSet.done,
      onChanged: (_) => onToggle(),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        'Set ${setIndex + 1}: $label',
        style: TextStyle(
          decoration: workoutSet.done
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          color:
              workoutSet.done ? Theme.of(context).colorScheme.outline : null,
        ),
      ),
      secondary: IconButton(
        tooltip: 'Remove set',
        icon: const Icon(Icons.close),
        onPressed: onRemove,
      ),
    );
  }
}
