import 'package:flutter/material.dart';

import 'workout_log.dart';

class ExerciseScreen extends StatelessWidget {
  const ExerciseScreen({super.key, required this.log, required this.exerciseId});

  final WorkoutLog log;
  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        final exercise = log.exercise(exerciseId);
        if (exercise == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Exercise removed')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(exercise.name),
            bottom: exercise.sets.isEmpty
                ? null
                : PreferredSize(
                    preferredSize: const Size.fromHeight(4),
                    child: LinearProgressIndicator(
                      value: exercise.doneCount / exercise.sets.length,
                      minHeight: 4,
                    ),
                  ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addSet(context),
            tooltip: 'Add set',
            icon: const Icon(Icons.add),
            label: const Text('Add set'),
          ),
          body: exercise.sets.isEmpty
              ? Center(
                  child: Text(
                    'No sets yet — add your first set.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
                  itemCount: exercise.sets.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final set = exercise.sets[index];
                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: Checkbox(
                          value: set.done,
                          onChanged: (_) =>
                              log.toggleSet(exercise.id, set.id),
                        ),
                        title: Text(
                          'Set ${index + 1}',
                          style: TextStyle(
                            decoration:
                                set.done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(set.label),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete set',
                          onPressed: () => log.removeSet(exercise.id, set.id),
                        ),
                        onTap: () => log.toggleSet(exercise.id, set.id),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _addSet(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final repsController = TextEditingController();
    final weightController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New set'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                autofocus: true,
                controller: repsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Reps'),
                validator: (value) {
                  final reps = int.tryParse(value ?? '');
                  if (reps == null || reps <= 0) return 'Enter a number > 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Weight in kg (optional)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final weight =
                      double.tryParse(value.trim().replaceAll(',', '.'));
                  if (weight == null || weight <= 0) {
                    return 'Enter a number > 0 or leave empty';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              log.addSet(
                exerciseId,
                reps: int.parse(repsController.text.trim()),
                weightKg: double.tryParse(
                  weightController.text.trim().replaceAll(',', '.'),
                ),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    repsController.dispose();
    weightController.dispose();
  }
}
