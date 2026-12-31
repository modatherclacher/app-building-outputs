import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../templates.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'preview_screen.dart';

const List<String> _kEmojiChoices = [
  '✨',
  '🛍️',
  '🎧',
  '⌚',
  '👜',
  '🍕',
  '☕',
  '🍰',
  '📚',
  '🎨',
  '📸',
  '🎵',
  '💻',
  '🌿',
  '📅',
  '⭐',
  '💡',
  '🎁',
  '🏋️',
  '🚀',
];

enum _LeaveAction { discard, saveAndLeave }

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.template, this.project});

  final AppTemplate template;
  final Project? project;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _taglineController;
  late final TextEditingController _buttonController;
  late String _projectId;
  late int _colorValue;
  late List<AppItem> _items;
  late bool _isExisting;
  late String _baseline;
  bool _allowPop = false;
  bool _leaveDialogOpen = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.project;
    final template = widget.template;
    _isExisting = existing != null;
    _projectId = existing?.id ?? newId('p');
    _nameController = TextEditingController(
      text: existing?.appName ?? template.defaultAppName,
    );
    _taglineController = TextEditingController(
      text: existing?.tagline ?? template.defaultTagline,
    );
    _buttonController = TextEditingController(
      text: existing?.buttonLabel ?? template.defaultButtonLabel,
    );
    _colorValue = existing?.colorValue ?? template.seedValue;
    _items = List<AppItem>.from(existing?.items ?? template.starterItems);
    _baseline = _snapshot();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  String _snapshot() {
    return jsonEncode({
      'name': _nameController.text.trim(),
      'tagline': _taglineController.text.trim(),
      'button': _buttonController.text.trim(),
      'color': _colorValue,
      'items': _items.map((item) => item.toJson()).toList(),
    });
  }

  bool get _dirty => _snapshot() != _baseline;

  String? _requiredValidator(String? value, String message) {
    if ((value ?? '').trim().isEmpty) return message;
    return null;
  }

  Future<bool> _saveDraft({bool showMessage = true}) async {
    HapticFeedback.selectionClick();
    FocusManager.instance.primaryFocus?.unfocus();
    final form = _formKey.currentState;
    if (form != null && !form.validate()) {
      if (showMessage) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          const SnackBar(content: Text('أكمل الحقول المطلوبة أولاً')),
        );
      }
      return false;
    }

    final project = Project(
      id: _projectId,
      templateId: widget.template.id,
      appName: _nameController.text.trim(),
      tagline: _taglineController.text.trim(),
      buttonLabel: _buttonController.text.trim(),
      colorValue: _colorValue,
      items: List<AppItem>.from(_items),
      updatedAt: DateTime.now(),
    );
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await state.saveProject(project);
    if (!mounted) return true;
    setState(() {
      _isExisting = true;
      _baseline = _snapshot();
      _allowPop = false;
    });
    if (showMessage) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('تم حفظ المشروع على جهازك')),
      );
    }
    return true;
  }

  Future<void> _openPreview() async {
    final saved = await _saveDraft(showMessage: false);
    if (!saved || !mounted) return;
    final state = AppScope.of(context);
    Project? project;
    for (final item in state.projects) {
      if (item.id == _projectId) {
        project = item;
        break;
      }
    }
    if (project == null) return;
    final navigator = Navigator.of(context);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PreviewScreen(project: project!, returnToEditor: true),
      ),
    );
  }

  Future<void> _editItem({AppItem? item}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await showModalBottomSheet<AppItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ItemEditorSheet(item: item),
    );
    if (result == null || !mounted) return;
    setState(() {
      final index = item == null
          ? -1
          : _items.indexWhere((entry) => entry.id == item.id);
      if (index == -1) {
        _items.add(result);
      } else {
        _items[index] = result;
      }
    });
  }

  void _removeItem(AppItem item) {
    final index = _items.indexWhere((entry) => entry.id == item.id);
    if (index == -1) return;
    setState(() => _items.removeAt(index));
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('تم حذف العنصر'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            if (!mounted) return;
            setState(() {
              _items.insert(index.clamp(0, _items.length), item);
            });
          },
        ),
      ),
    );
  }

  Future<void> _handlePopAttempt() async {
    if (_leaveDialogOpen) return;
    _leaveDialogOpen = true;
    FocusManager.instance.primaryFocus?.unfocus();
    final action = await showDialog<_LeaveAction>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.edit_note_rounded, color: scheme.primary),
          title: const Text('تغييرات غير محفوظة'),
          content: const Text('هل تريد حفظ تعديلاتك قبل الخروج؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('متابعة التعديل'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(_LeaveAction.discard),
              child: const Text('تجاهل'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(_LeaveAction.saveAndLeave),
              child: const Text('حفظ والخروج'),
            ),
          ],
        );
      },
    );
    _leaveDialogOpen = false;
    if (!mounted) return;
    if (action == _LeaveAction.saveAndLeave) {
      final saved = await _saveDraft(showMessage: false);
      if (!saved || !mounted) return;
      _popNow();
    } else if (action == _LeaveAction.discard) {
      _popNow();
    }
  }

  void _popNow() {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final template = widget.template;

    return PopScope<Object?>(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handlePopAttempt();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isExisting ? 'تعديل المشروع' : 'تخصيص القالب'),
          actions: [
            TextButton(
              onPressed: () => _saveDraft(),
              child: const Text('حفظ'),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                EmojiBadge(
                                  emoji: template.emoji,
                                  size: 56,
                                  radius: 18,
                                  backgroundColor: Color(template.seedValue)
                                      .withValues(alpha: 0.14),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'قالب ${template.name}',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'عدّل المحتوى ثم عاين النتيجة قبل الحفظ.',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _EditorSection(
                              title: 'هوية التطبيق',
                              icon: Icons.badge_outlined,
                              child: Column(
                                children: [
                                  TextFormField(
                                    key: const ValueKey('app_name_field'),
                                    controller: _nameController,
                                    textInputAction: TextInputAction.next,
                                    maxLength: 28,
                                    onChanged: (_) => setState(() {}),
                                    validator: (value) => _requiredValidator(
                                      value,
                                      'أدخل اسماً لتطبيقك',
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'اسم التطبيق',
                                      hintText: 'مثال: متجري',
                                      prefixIcon: Icon(Icons.title_rounded),
                                      counterText: '',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: const ValueKey('tagline_field'),
                                    controller: _taglineController,
                                    textInputAction: TextInputAction.next,
                                    maxLength: 64,
                                    minLines: 1,
                                    maxLines: 3,
                                    onChanged: (_) => setState(() {}),
                                    decoration: const InputDecoration(
                                      labelText: 'الوصف المختصر',
                                      hintText: 'جملة قصيرة تعرّف بتطبيقك',
                                      prefixIcon: Icon(Icons.notes_rounded),
                                      counterText: '',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: const ValueKey('button_field'),
                                    controller: _buttonController,
                                    textInputAction: TextInputAction.done,
                                    maxLength: 20,
                                    onChanged: (_) => setState(() {}),
                                    validator: (value) => _requiredValidator(
                                      value,
                                      'أدخل نص الزر الرئيسي',
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'نص الزر الرئيسي',
                                      hintText: 'مثال: اطلب الآن',
                                      prefixIcon: Icon(
                                        Icons.smart_button_outlined,
                                      ),
                                      counterText: '',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _EditorSection(
                              title: 'اللون الأساسي',
                              icon: Icons.palette_outlined,
                              subtitle: 'يُستخدم لتوليد ألوان الواجهة كاملة.',
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  for (final option in kAppColorOptions)
                                    _ColorSwatch(
                                      option: option,
                                      selected:
                                          _colorValue == option.color.toARGB32(),
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(() {
                                          _colorValue = option.color.toARGB32();
                                        });
                                      },
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _EditorSection(
                              title: 'محتوى الشاشة',
                              icon: Icons.view_agenda_outlined,
                              subtitle:
                                  'ستظهر هذه العناصر تحت عنوان «${template.sectionTitle}».',
                              child: Column(
                                children: [
                                  if (_items.isEmpty)
                                    const _NoItemsBox()
                                  else
                                    for (final item in _items)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 10),
                                        child: _EditorItemTile(
                                          item: item,
                                          onEdit: () => _editItem(item: item),
                                          onDelete: () => _removeItem(item),
                                        ),
                                      ),
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () => _editItem(),
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('إضافة عنصر'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            key: const ValueKey('preview_button'),
            onPressed: _openPreview,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('حفظ ومعاينة التطبيق'),
          ),
        ),
      ),
    );
  }
}

class _EditorSection extends StatelessWidget {
  const _EditorSection({
    required this.title,
    required this.icon,
    required this.child,
    this.subtitle,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppColorOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'اللون ${option.name}',
      child: Tooltip(
        message: option.name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: option.color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? scheme.onSurface
                    : scheme.outlineVariant.withValues(alpha: 0.5),
                width: selected ? 3 : 1.5,
              ),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 24)
                : null,
          ),
        ),
      ),
    );
  }
}

class _EditorItemTile extends StatelessWidget {
  const _EditorItemTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final AppItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          EmojiBadge(
            emoji: item.emoji,
            size: 48,
            radius: 14,
            backgroundColor: scheme.surfaceContainerLow,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (item.subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: 'تعديل العنصر',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'حذف العنصر',
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          ),
        ],
      ),
    );
  }
}

class _NoItemsBox extends StatelessWidget {
  const _NoItemsBox();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 28, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            'لا توجد عناصر بعد',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'أضف عنصراً واحداً على الأقل ليظهر في المعاينة.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemEditorSheet extends StatefulWidget {
  const _ItemEditorSheet({this.item});

  final AppItem? item;

  @override
  State<_ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<_ItemEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late String _emoji;

  @override
  void initState() {
    super.initState();
    _emoji = widget.item?.emoji ?? _kEmojiChoices.first;
    _titleController = TextEditingController(text: widget.item?.title ?? '');
    _subtitleController =
        TextEditingController(text: widget.item?.subtitle ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      AppItem(
        id: widget.item?.id ?? newId('i'),
        emoji: _emoji,
        title: _titleController.text.trim(),
        subtitle: _subtitleController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.item != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? 'تعديل العنصر' : 'إضافة عنصر جديد',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'اختر أيقونة، ثم اكتب عنواناً ووصفاً قصيراً.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'الأيقونة',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final emoji in _kEmojiChoices)
                    _EmojiOption(
                      emoji: emoji,
                      selected: _emoji == emoji,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _emoji = emoji);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('item_title_field'),
                controller: _titleController,
                textInputAction: TextInputAction.next,
                maxLength: 34,
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'أدخل عنواناً للعنصر';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'العنوان',
                  hintText: 'مثال: سماعات لاسلكية',
                  prefixIcon: Icon(Icons.title_rounded),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subtitleController,
                textInputAction: TextInputAction.done,
                maxLength: 60,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'الوصف المختصر (اختياري)',
                  hintText: 'مثال: عزل ضجيج وبطارية طويلة',
                  prefixIcon: Icon(Icons.notes_rounded),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(isEditing ? 'حفظ التعديل' : 'إضافة العنصر'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiOption extends StatelessWidget {
  const _EmojiOption({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'أيقونة $emoji',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.contain,
              child: Text(emoji, style: const TextStyle(height: 1)),
            ),
          ),
        ),
      ),
    );
  }
}
