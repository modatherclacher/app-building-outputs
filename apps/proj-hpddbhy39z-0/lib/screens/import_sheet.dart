import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../services/import_service.dart';
import '../state/scopes.dart';
import '../widgets/common.dart';

Future<Book?> showImportSheet(BuildContext context) {
  return showDetentSheet<Book>(
    context,
    initialSize: 0.9,
    minSize: 0.55,
    maxSize: 0.96,
    builder: (sheetContext, scrollController) {
      return _ImportSheetContent(scrollController: scrollController);
    },
  );
}

class _ImportSheetContent extends StatefulWidget {
  const _ImportSheetContent({required this.scrollController});

  final ScrollController scrollController;

  @override
  State<_ImportSheetContent> createState() => _ImportSheetContentState();
}

class _ImportSheetContentState extends State<_ImportSheetContent> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _textController = TextEditingController();

  int _mode = 0;
  bool _busy = false;
  String? _error;
  String? _fileName;
  ImportedDraft? _draft;
  LibraryCategory _category = LibraryCategory.novels;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      const typeGroup = XTypeGroup(
        label: 'كتب PDF و EPUB و TXT',
        extensions: ['pdf', 'epub', 'txt', 'md'],
      );
      final file = await openFile(acceptedTypeGroups: [typeGroup]);
      if (file == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _busy = true;
        _error = null;
        _fileName = file.name;
      });
      final draft = await parseImportedFile(fileName: file.name, bytes: bytes);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _draft = draft;
        _titleController.text = draft.title;
        _authorController.text = draft.author == 'مؤلف غير معروف'
            ? ''
            : draft.author;
        _category = _guessCategory(draft.title);
      });
    } on ImportException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.message;
        _draft = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error =
            'تعذرت قراءة الملف. تأكد من أن الملف سليم وأن الصيغة PDF أو EPUB أو TXT.';
        _draft = null;
      });
    }
  }

  LibraryCategory _guessCategory(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('شعر') || lower.contains('ديوان')) {
      return LibraryCategory.poetry;
    }
    if (lower.contains('تاريخ') || lower.contains('رحلة')) {
      return LibraryCategory.history;
    }
    if (lower.contains('فلسف')) return LibraryCategory.philosophy;
    if (lower.contains('نفس')) return LibraryCategory.psychology;
    if (lower.contains('اقتصاد') || lower.contains('مال')) {
      return LibraryCategory.economics;
    }
    return LibraryCategory.novels;
  }

  void _addImportedBook() {
    final controller = LibraryScope.read(context);
    FocusScope.of(context).unfocus();
    final title = _titleController.text.trim();
    final author = _authorController.text.trim();

    List<BookChapter> chapters;
    String formatLabel;

    if (_mode == 0) {
      if (_draft == null) {
        setState(() => _error = 'اختر ملفًا أولًا ثم أضفه إلى المكتبة.');
        return;
      }
      chapters = _draft!.chapters;
      formatLabel = _draft!.formatLabel;
    } else {
      chapters = chaptersFromPastedText(_textController.text);
      formatLabel = 'نص';
      if (_textController.text.trim().isEmpty) {
        setState(() => _error = 'الصق نص الكتاب أولًا.');
        return;
      }
      if (chapters.isEmpty) {
        setState(() => _error = 'لم نعثر على نص صالح في المساحة الملصوقة.');
        return;
      }
    }

    if (title.isEmpty && _mode == 1) {
      setState(() => _error = 'اكتب عنوان الكتاب.');
      return;
    }

    final book = controller.addImportedBook(
      title: title.isEmpty ? 'كتاب بلا عنوان' : title,
      author: author,
      category: _category,
      chapters: chapters,
      formatLabel: formatLabel,
    );
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(book);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final draft = _draft;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.library_add_rounded,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أضف كتابك إلى المكتبة',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'PDF أو EPUB أو TXT، ويظهر كنص متصل داخل القارئ.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: 0,
              icon: Icon(Icons.upload_file_rounded, size: 18),
              label: Text('ملف من الجهاز'),
            ),
            ButtonSegment(
              value: 1,
              icon: Icon(Icons.content_paste_rounded, size: 18),
              label: Text('لصق نص'),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (selection) {
            HapticFeedback.selectionClick();
            setState(() {
              _mode = selection.first;
              _error = null;
            });
          },
        ),
        const SizedBox(height: 18),
        if (_mode == 0) ...[
          _buildFilePicker(context, draft),
          if (draft != null) ...[
            const SizedBox(height: 16),
            _buildPreview(context, draft),
          ],
        ] else ...[
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'عنوان الكتاب',
              hintText: 'مثال: رواية لم تكتمل',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _authorController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'المؤلف (اختياري)',
              hintText: 'اسم الكاتب',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            minLines: 8,
            maxLines: 14,
            textAlignVertical: TextAlignVertical.top,
            decoration: const InputDecoration(
              labelText: 'نص الكتاب',
              alignLabelWithHint: true,
              hintText: 'الصق هنا نص الكتاب أو الرواية كاملًا…',
            ),
          ),
        ],
        if (_mode == 0 && draft != null) ...[
          const SizedBox(height: 16),
          _buildMetadataFields(context),
        ] else if (_mode == 0 && draft == null) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<LibraryCategory>(
            initialValue: _category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'التصنيف'),
            items: _fileCategories()
                .map(
                  (category) => DropdownMenuItem(
                    value: category,
                    child: Text('${category.emoji} ${category.label}'),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
        ],
        if (_mode == 1) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<LibraryCategory>(
            initialValue: _category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'التصنيف'),
            items: _fileCategories()
                .map(
                  (category) => DropdownMenuItem(
                    value: category,
                    child: Text('${category.emoji} ${category.label}'),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: colors.onErrorContainer,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _busy || (_mode == 0 && draft == null)
              ? null
              : _addImportedBook,
          icon: const Icon(Icons.add_rounded),
          label: const Text('أضف إلى المكتبة'),
        ),
        const SizedBox(height: 10),
        Text(
          'لا نرفع ملفاتك إلى أي مكان. تتم القراءة والاستيراد على جهازك.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  List<LibraryCategory> _fileCategories() => const [
        LibraryCategory.novels,
        LibraryCategory.stories,
        LibraryCategory.poetry,
        LibraryCategory.literature,
        LibraryCategory.philosophy,
        LibraryCategory.history,
        LibraryCategory.psychology,
        LibraryCategory.economics,
        LibraryCategory.culture,
      ];

  Widget _buildFilePicker(BuildContext context, ImportedDraft? draft) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fileName = _fileName;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.secondaryContainer,
            ),
            child: _busy
                ? Padding(
                    padding: const EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.6,
                      color: colors.onSecondaryContainer,
                    ),
                  )
                : Icon(
                    draft == null
                        ? Icons.cloud_upload_outlined
                        : Icons.task_alt_rounded,
                    color: colors.onSecondaryContainer,
                    size: 30,
                  ),
          ),
          const SizedBox(height: 14),
          Text(
            _busy
                ? 'جارٍ تحليل الملف واستخراج النص…'
                : fileName == null
                    ? 'اختر ملفًا من جهازك'
                    : fileName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            draft == null
                ? 'الصيغ المدعومة: PDF نصي، EPUB، TXT. الحد الأقصى المقترح 20 ميجابايت.'
                : 'جاهز للإضافة: ${draft.formatLabel} • ${arDigits(draft.chapters.length)} فصول • ${arDigits(draft.wordCount)} كلمة',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _busy ? null : _pickFile,
            icon: Icon(
              draft == null
                  ? Icons.folder_open_rounded
                  : Icons.swap_horiz_rounded,
            ),
            label: Text(draft == null ? 'اختيار ملف' : 'اختيار ملف آخر'),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(BuildContext context, ImportedDraft draft) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_rounded, color: colors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'معاينة النص',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              MetaPill(
                label: draft.formatLabel,
                compact: true,
                foreground: colors.onPrimaryContainer,
                background: colors.primaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            draft.preview,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataFields(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _titleController,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'عنوان الكتاب'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _authorController,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'المؤلف',
            hintText: 'اتركه فارغًا إن لم تعرف المؤلف',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<LibraryCategory>(
          initialValue: _category,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'التصنيف'),
          items: _fileCategories()
              .map(
                (category) => DropdownMenuItem(
                  value: category,
                  child: Text('${category.emoji} ${category.label}'),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) setState(() => _category = value);
          },
        ),
      ],
    );
  }
}
