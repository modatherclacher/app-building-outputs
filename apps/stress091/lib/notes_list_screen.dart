import 'package:flutter/material.dart';

import 'note.dart';
import 'add_note_screen.dart';

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes'), centerTitle: true),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          if (store.notes.isEmpty) {
            return const Center(
              child: Text('No notes yet.\nTap + to add one.', textAlign: TextAlign.center),
            );
          }
          return ListView.separated(
            itemCount: store.notes.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final note = store.notes[index];
              return ListTile(
                leading: const Icon(Icons.sticky_note_2_outlined),
                title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: note.body.isEmpty
                    ? null
                    : Text(note.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                onLongPress: () => _confirmDelete(context, note),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AddNoteScreen(store: store),
              fullscreenDialog: true,
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Note note) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('"${note.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              store.remove(note.id);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
