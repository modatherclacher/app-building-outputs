import 'package:flutter/material.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import 'add_note_screen.dart';

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final notes = store.notes;

        return Scaffold(
          appBar: AppBar(title: const Text('Notes')),
          body: notes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.note_alt_outlined,
                          size: 64, color: colorScheme.outline),
                      const SizedBox(height: 12),
                      Text(
                        'No notes yet',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap + to add your first note',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Dismissible(
                      key: ValueKey(note.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: colorScheme.errorContainer,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: Icon(Icons.delete_outline,
                            color: colorScheme.onErrorContainer),
                      ),
                      onDismissed: (_) => store.remove(note),
                      child: ListTile(
                        leading: Icon(Icons.sticky_note_2_outlined,
                            color: colorScheme.primary),
                        title: Text(note.displayTitle),
                        subtitle: note.body.isEmpty
                            ? null
                            : Text(
                                note.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Add note',
            onPressed: () async {
              final note = await Navigator.of(context).push<Note>(
                MaterialPageRoute(builder: (_) => const AddNoteScreen()),
              );
              if (note != null) {
                store.add(note);
              }
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
