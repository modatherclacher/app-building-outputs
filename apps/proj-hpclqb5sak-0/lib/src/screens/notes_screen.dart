import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late final List<_Note> _notes;

  @override
  void initState() {
    super.initState();
    _notes = [
      _Note(
        id: 'welcome',
        title: 'Welcome to Pocket Toolkit',
        body:
            'Everything here works offline.\n\nUse Calculator for quick sums, Converter for units, Passwords for strong logins, and Notes for ideas like this one.\n\nNotes are kept in memory for this session.',
        updatedAt: DateTime.now(),
      ),
    ];
  }

  Future<void> _openEditor([_Note? note]) async {
    FocusScope.of(context).unfocus();
    final saved = await Navigator.of(context).push<_Note>(
      MaterialPageRoute(builder: (_) => _NoteEditorPage(note: note)),
    );
    if (!mounted || saved == null) {
      return;
    }
    setState(() {
      final index = _notes.indexWhere((item) => item.id == saved.id);
      if (index == -1) {
        _notes.insert(0, saved);
      } else {
        _notes[index] = saved;
      }
    });
  }

  void _deleteNote(_Note note) {
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _notes.removeAt(index));
    showAppSnackBar(
      context,
      'Note deleted.',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (!mounted) {
            return;
          }
          setState(() {
            final insertAt = index < _notes.length ? index : _notes.length;
            _notes.insert(insertAt, note);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (_notes.isEmpty) {
      return _buildEmptyState(context, theme, scheme);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${_notes.length} ${_notes.length == 1 ? 'note' : 'notes'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New note'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < _notes.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _NoteCard(
            note: _notes[i],
            onTap: () => _openEditor(_notes[i]),
            onDelete: () => _deleteNote(_notes[i]),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState(
      BuildContext context, ThemeData theme, ColorScheme scheme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minHeight: math.max(0.0, constraints.maxHeight - 32)),
            child: Center(
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.65)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.edit_note_rounded,
                        size: 38,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'A blank page, ready when you are',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Capture a quick thought, a checklist or a reminder. Notes stay on this device for this session.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => _openEditor(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create a note'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.onTap,
    required this.onDelete,
  });

  final _Note note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Note actions',
                    padding: EdgeInsets.zero,
                    icon: Icon(Icons.more_vert_rounded,
                        color: scheme.onSurfaceVariant),
                    onSelected: (value) {
                      if (value == 'edit') {
                        onTap();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('Edit note'),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded, size: 20),
                            SizedBox(width: 12),
                            Text('Delete note'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (note.body.isNotEmpty) ...[
                      Text(
                        note.body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded,
                            size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            formatNoteDate(note.updatedAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note {
  const _Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;
}

class _NoteEditorPage extends StatefulWidget {
  const _NoteEditorPage({this.note});

  final _Note? note;

  @override
  State<_NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<_NoteEditorPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  bool get _canSave =>
      _titleController.text.trim().isNotEmpty ||
      _bodyController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = TextEditingController(text: widget.note?.body ?? '');
    _titleController.addListener(_handleChange);
    _bodyController.addListener(_handleChange);
  }

  @override
  void dispose() {
    _titleController.removeListener(_handleChange);
    _bodyController.removeListener(_handleChange);
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _handleChange() {
    setState(() {});
  }

  void _save() {
    if (!_canSave) {
      return;
    }
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    final existing = widget.note;
    final note = _Note(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'Untitled note' : title,
      body: body,
      updatedAt: DateTime.now(),
    );
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.note != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit note' : 'New note')),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLines: 1,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Note title',
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _bodyController,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                  decoration: const InputDecoration(
                    labelText: 'Note',
                    hintText: 'Write it down...',
                    alignLabelWithHint: true,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _canSave ? _save : null,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save note'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
