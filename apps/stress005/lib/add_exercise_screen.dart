import 'package:flutter/material.dart';
import 'models.dart';

class AddExerciseSheet extends StatefulWidget {
  const AddExerciseSheet({super.key, required this.log});

  final WorkoutLog log;

  @override
  State<AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends State<AddExerciseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _repsController = TextEditingController(text: '10');
  final _weightController = TextEditingController(text: '20');
  int _setCount = 3;

  @override
  void dispose() {
    _nameController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.log.addExercise(
      _nameController.text,
      _setCount,
      int.tryParse(_repsController.text) ?? 10,
      double.tryParse(_weightController.text) ?? 0,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New exercise',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Exercise name',
                  hintText: 'e.g. Bench Press',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Enter a name' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Sets'),
                  const SizedBox(width: 12),
                  IconButton(
                    tooltip: 'Fewer sets',
                    onPressed: _setCount > 1
                        ? () => setState(() => _setCount--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_setCount', style: Theme.of(context).textTheme.titleMedium),
                  IconButton(
                    tooltip: 'More sets',
                    onPressed: _setCount < 20
                        ? () => setState(() => _setCount++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _repsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reps per set',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          int.tryParse(value ?? '') == null || int.parse(value!) < 1
                              ? 'Invalid'
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          double.tryParse(value ?? '') == null || double.parse(value!) < 0
                              ? 'Invalid'
                              : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check),
                label: const Text('Add to log'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
