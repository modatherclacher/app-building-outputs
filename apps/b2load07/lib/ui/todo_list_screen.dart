import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../store/todo_store.dart';
import 'add_todo_sheet.dart';

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key, required this.store});

  final TodoStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Load test b2load07'),
        actions: [
          ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              return IconButton(
                tooltip: 'Clear completed',
                icon: const Icon(Icons.clear_all_rounded),
                onPressed:
                    store.completedCount > 0 ? store.clearCompleted : null,
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final todos = store.todos;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SegmentedButton<TodoFilter>(
                  segments: const [
                    ButtonSegment(
                      value: TodoFilter.all,
                      icon: Icon(Icons.list_rounded),
                      label: Text('All'),
                    ),
                    ButtonSegment(
                      value: TodoFilter.active,
                      icon: Icon(Icons.radio_button_unchecked),
                      label: Text('Active'),
                    ),
                    ButtonSegment(
                      value: TodoFilter.done,
                      icon: Icon(Icons.check_circle_outline),
                      label: Text('Done'),
                    ),
                  ],
                  selected: {store.filter},
                  onSelectionChanged: (selection) =>
                      store.setFilter(selection.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${store.remainingCount} of ${store.totalCount} remaining',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              Expanded(
                child: todos.isEmpty
                    ? _EmptyState(filter: store.filter)
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 96),
                        children: [
                          for (final todo in todos)
                            _TodoTile(todo: todo, store: store),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddTodoSheet(context, store),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({required this.todo, required this.store});

  final Todo todo;
  final TodoStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: 0,
      color: todo.done ? scheme.surfaceContainerHighest : scheme.surface,
      child: ListTile(
        leading: Checkbox(
          value: todo.done,
          onChanged: (_) => store.toggle(todo.id),
        ),
        title: Text(
          todo.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            decoration: todo.done ? TextDecoration.lineThrough : null,
            color: todo.done ? scheme.outline : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PriorityTag(priority: todo.priority),
            IconButton(
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => store.remove(todo.id),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityTag extends StatelessWidget {
  const _PriorityTag({required this.priority});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final color = priority.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final TodoFilter filter;

  @override
  Widget build(BuildContext context) {
    final (icon, title, subtitle) = switch (filter) {
      TodoFilter.all => (
          Icons.checklist_rounded,
          'No tasks yet',
          'Tap "Add task" to get started.',
        ),
      TodoFilter.active => (
          Icons.task_alt,
          'All done here',
          'No active tasks right now.',
        ),
      TodoFilter.done => (
          Icons.history,
          'Nothing completed',
          'Finished tasks will show up here.',
        ),
    };
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
