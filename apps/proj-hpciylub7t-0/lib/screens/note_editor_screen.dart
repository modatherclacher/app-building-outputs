import 'package:flutter/material.dart';

import '../models/note.dart';
import '../widgets/label_dot.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({
    super.key,
    this.note,
    required this.onSave,
    this.onDelete,
  });

  final Note? note;
  final ValueChanged<Note> onSave;
  final ValueChanged<String>? onDelete;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final FocusNode _bodyFocus;
  late NoteLabel _label;
  bool _allowPop = false;

  bool get _isEditing => widget.note != null;

  bool get _canSave =>
      _titleController.text.trim().isNotEmpty ||
      _bodyController.text.trim().isNotEmpty;

  bool get _hasUnsavedChanges {
    final original = widget.note;
    if (original == null) {
      return _titleController.text.trim().isNotEmpty ||
          _bodyController.text.trim().isNotEmpty;
    }
    return _titleController.text.trim() != original.title.trim() ||
        _bodyController.text.trim() != original.body.trim() ||
        _label != original.label;
  }

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _titleController = TextEditingController(text: note?.title ?? '');
    _bodyController = TextEditingController(text: note?.body ?? '');
    _bodyFocus = FocusNode();
    _label = note?.label ?? NoteLabel.none;
    _titleController.addListener(_handleTextChanged);
    _bodyController.addListener(_handleTextChanged);
  }

  void _handleTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_handleTextChanged);
    _bodyController.removeListener(_handleTextChanged);
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    if (title.isEmpty && body.isEmpty) return;

    final now = DateTime.now();
    final existing = widget.note;
    final note = Note(
      id: existing?.id ?? 'note-${now.microsecondsSinceEpoch}',
      title: title,
      body: body,
      label: _label,
      updatedAt: now,
    );
    widget.onSave(note);
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final existing = widget.note;
    final onDelete = widget.onDelete;
    if (existing == null || onDelete == null) return;

    _bodyFocus.unfocus();
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف الملاحظة؟'),
          content: const Text(
            'سيتم حذف هذه الملاحظة نهائيًا. لا يمكن التراجع عن هذا الإجراء.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: _destructiveButtonStyle(scheme),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      onDelete(existing.id);
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDiscard() async {
    final scheme = Theme.of(context).colorScheme;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تجاهل التعديلات؟'),
          content: const Text(
            'لديك تغييرات غير محفوظة. إذا خرجت الآن، ستفقد ما كتبته.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('متابعة التعديل'),
            ),
            FilledButton(
              style: _destructiveButtonStyle(scheme),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('تجاهل'),
            ),
          ],
        );
      },
    );

    if (discard == true && mounted) {
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
    }
  }

  ButtonStyle _destructiveButtonStyle(ColorScheme scheme) {
    return FilledButton.styleFrom(
      backgroundColor: scheme.error,
      foregroundColor: scheme.onError,
      minimumSize: const Size(64, 44),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final titleStyle = theme.textTheme.headlineSmall?.copyWith(
      fontSize: 25,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: scheme.onSurface,
    );
    final titleHintStyle = titleStyle?.copyWith(
      color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
    );
    final bodyStyle = theme.textTheme.bodyLarge?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.8,
      color: scheme.onSurface,
    );
    final bodyHintStyle = bodyStyle?.copyWith(
      color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
    );

    return PopScope<void>(
      canPop: _allowPop || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: _isEditing ? 'رجوع' : 'إغلاق',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(_isEditing ? 'تعديل الملاحظة' : 'ملاحظة جديدة'),
          actions: [
            if (_isEditing)
              IconButton(
                tooltip: 'حذف الملاحظة',
                onPressed: _confirmDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              )
            else
              const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _titleController,
                        autofocus: !_isEditing,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 1,
                        maxLines: 4,
                        style: titleStyle,
                        cursorColor: scheme.primary,
                        onSubmitted: (_) => _bodyFocus.requestFocus(),
                        decoration: InputDecoration(
                          hintText: 'العنوان',
                          hintStyle: titleHintStyle,
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: scheme.outlineVariant,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _bodyController,
                        focusNode: _bodyFocus,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 8,
                        maxLines: null,
                        style: bodyStyle,
                        cursorColor: scheme.primary,
                        decoration: InputDecoration(
                          hintText: 'ابدأ الكتابة…',
                          hintStyle: bodyHintStyle,
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Text(
                        'التصنيف',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: [
                          for (final label in NoteLabel.values)
                            _LabelOption(
                              label: label,
                              selected: _label == label,
                              reduceMotion: reduceMotion,
                              onTap: () => setState(() => _label = label),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              _buildSaveBar(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveBar(ThemeData theme) {
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _canSave ? _save : null,
              child: Text(_isEditing ? 'حفظ التعديلات' : 'حفظ الملاحظة'),
            ),
          ),
        ),
      ),
    );
  }
}

class _LabelOption extends StatelessWidget {
  const _LabelOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.reduceMotion,
  });

  final NoteLabel label;
  final bool selected;
  final VoidCallback onTap;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final color = label.colorFor(theme.brightness);
    final background = selected
        ? Color.alphaBlend(
            color.withValues(alpha: isDark ? 0.22 : 0.13),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final checkColor = label == NoteLabel.none
        ? scheme.onSurfaceVariant
        : color;

    return Semantics(
      button: true,
      selected: selected,
      label: label.label,
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? color : scheme.outlineVariant),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(9),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LabelDot(color: color, size: 10),
                  const SizedBox(width: 8),
                  Text(
                    label.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.check_rounded, size: 16, color: checkColor),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
