import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../services/book_importer.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';

enum _ImportStage { idle, reading, extracting, preview, error }

int _countWords(String text) => RegExp(r'\S+').allMatches(text).length;

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();

  _ImportStage _stage = _ImportStage.idle;
  double _progress = 0;
  int? _totalBytes;
  int _fileSize = 0;
  String _fileName = '';
  String _extension = '';
  String _error = '';
  String _extractedText = '';
  int _wordCount = 0;
  BookCategory _category = BookCategory.culture;
  bool _adding = false;
  int _runId = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  bool _isStale(int runId) => !mounted || runId != _runId;

  String _emojiFor(String extension) {
    if (extension == 'pdf') return '📄';
    if (extension == 'epub') return '📘';
    if (extension == 'txt') return '📝';
    return '📚';
  }

  void _cancel() {
    _runId++;
    HapticFeedback.selectionClick();
    setState(() {
      _stage = _ImportStage.idle;
      _progress = 0;
      _totalBytes = null;
    });
  }

  Future<void> _pickFile() async {
    if (_stage == _ImportStage.reading || _stage == _ImportStage.extracting) {
      return;
    }
    PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'epub', 'txt'],
        dialogTitle: 'اختر ملف الكتاب',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stage = _ImportStage.error;
        _error = 'تعذّر فتح منتقي الملفات. حاول مرة أخرى.';
      });
      return;
    }
    if (file == null || !mounted) return;

    final name = file.name;
    final extension = extensionOf(name);
    if (extension.isEmpty) {
      setState(() {
        _fileName = name;
        _extension = '';
        _stage = _ImportStage.error;
        _error =
            'صيغة الملف غير مدعومة. اختر ملفًا بصيغة PDF أو EPUB أو TXT.';
      });
      return;
    }

    final runId = ++_runId;
    setState(() {
      _stage = _ImportStage.reading;
      _progress = 0;
      _totalBytes = null;
      _fileSize = 0;
      _fileName = name;
      _extension = extension;
      _error = '';
      _extractedText = '';
      _wordCount = 0;
      _adding = false;
    });

    try {
      int? total;
      try {
        total = await file.length();
      } catch (_) {
        total = null;
      }
      if (_isStale(runId)) return;
      if (total != null && total > 0) {
        setState(() => _totalBytes = total);
      }

      final builder = BytesBuilder(copy: false);
      var received = 0;
      var lastProgress = 0.0;
      await for (final chunk in file.readAsByteStream()) {
        if (_isStale(runId)) return;
        builder.add(chunk);
        received += chunk.length;
        if (total != null && total > 0) {
          final value = (received / total).clamp(0.0, 1.0).toDouble();
          if (value - lastProgress >= 0.01 || value >= 1.0) {
            lastProgress = value;
            if (mounted) setState(() => _progress = value);
          }
        }
      }
      if (_isStale(runId)) return;

      final bytes = builder.takeBytes();
      if (bytes.isEmpty) {
        throw ImportException('الملف فارغ ولا يحتوي على بيانات.');
      }

      setState(() {
        _stage = _ImportStage.extracting;
        _fileSize = bytes.length;
        _progress = 0;
      });

      final job = ImportJob(bytes: bytes, extension: extension);
      final content = await compute(extractBookContent, job);
      final wordCount = await compute(_countWords, content.text);
      if (_isStale(runId)) return;

      final fallbackTitle = fileNameWithoutExtension(name);
      _titleController.text = content.title.trim().isNotEmpty
          ? content.title.trim()
          : fallbackTitle;
      _authorController.text = content.author.trim();
      setState(() {
        _stage = _ImportStage.preview;
        _extractedText = content.text;
        _wordCount = wordCount;
        _category = BookCategory.culture;
        _adding = false;
      });
    } on ImportException catch (error) {
      if (_isStale(runId)) return;
      setState(() {
        _stage = _ImportStage.error;
        _error = error.message;
      });
    } catch (_) {
      if (_isStale(runId)) return;
      setState(() {
        _stage = _ImportStage.error;
        _error =
            'حدث خطأ غير متوقع أثناء قراءة الملف. تأكد من سلامة الملف وحاول مرة أخرى.';
      });
    }
  }

  Future<void> _addToLibrary() async {
    if (_adding || _extractedText.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _adding = true);
    final title = _titleController.text.trim().isEmpty
        ? 'كتاب بلا عنوان'
        : _titleController.text.trim();
    final author = _authorController.text.trim().isEmpty
        ? 'مؤلف غير معروف'
        : _authorController.text.trim();
    final category = _category;
    final extension = _extension;
    final size = _fileSize;
    final wordCount = _wordCount;
    final text = _extractedText;

    try {
      final chapters = await compute(buildImportedChapters, text);
      if (!mounted) return;
      final extLabel = extension.toUpperCase();
      final book = Book(
        id: 'imported-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        author: author,
        category: category,
        description:
            'كتاب مستورد من ملف $extLabel (${formatBytes(size)}) يحتوي على ${groupedNumber(wordCount)} كلمة. حُفظ نصه كاملًا في مكتبتك ليُقرأ داخل القارئ المتصل.',
        chapters: chapters,
        paletteIndex: title.hashCode.abs() % coverPalettes.length,
        emoji: _emojiFor(extension),
        isClassic: false,
        source: 'مستورد من $extLabel',
        isImported: true,
        importedFormat: extension,
        importedBytes: size,
        addedAt: DateTime.now(),
      );
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      widget.state.addImportedBook(book);
      HapticFeedback.mediumImpact();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('تمت إضافة «$title» إلى مكتبتك')),
        );
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BookDetailsScreen(
            state: widget.state,
            bookId: book.id,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _adding = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذّرت إضافة الكتاب إلى المكتبة. حاول مرة أخرى.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة كتبي')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: switch (_stage) {
            _ImportStage.idle => _buildIdle(context),
            _ImportStage.reading => _buildReading(context),
            _ImportStage.extracting => _buildExtracting(context),
            _ImportStage.preview => _buildPreview(context),
            _ImportStage.error => _buildError(context),
          },
        ),
      ),
    );
  }

  Widget _buildIdle(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      children: [
        Center(
          child: Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary.withValues(alpha: 0.12),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
            ),
            child: Icon(
              Icons.upload_file_rounded,
              size: 42,
              color: scheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'أضف كتبك إلى المكتبة',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 8),
        Text(
          'اختر ملف PDF أو EPUB أو TXT من جهازك، وسنستخرج النص ونضيفه إلى مكتبتك ليُقرأ داخل القارئ المتصل مع كل مزايا المكتبة.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _pickFile,
          style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
          icon: const Icon(Icons.folder_open_rounded),
          label: const Text('اختر ملفًا'),
        ),
        const SizedBox(height: 24),
        const _FormatCard(
          emoji: '📄',
          title: 'PDF — كتب ومستندات',
          description:
              'نستخرج النص من ملفات PDF النصية، مهما كان حجمها كبيرًا. أما الملفات الممسوحة ضوئيًا (الصور) فلا يمكن استخراج نصها.',
        ),
        const SizedBox(height: 10),
        const _FormatCard(
          emoji: '📘',
          title: 'EPUB — كتب إلكترونية',
          description:
              'نقرأ عنوان الكتاب والمؤلف من ملف EPUB، ونحوّل فصوله إلى نص متصل مرتّب داخل القارئ.',
        ),
        const SizedBox(height: 10),
        const _FormatCard(
          emoji: '📝',
          title: 'TXT — نصوص عادية',
          description:
              'ملفات النص العادي بترميز UTF-8 أو غيره، مع تقسيم تلقائي إلى فصول عند العناوين مثل «الفصل» و«الباب».',
        ),
        const SizedBox(height: 18),
        SurfaceBox(
          radius: 18,
          padding: const EdgeInsets.all(14),
          color: scheme.surfaceContainerLow,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تُستخرج النصوص على جهازك دون رفعها إلى أي خدمة، ولا نضع حدًّا لحجم الملف. الكتب الضخمة قد تستغرق وقتًا أطول في الاستخراج.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReading(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = arDigits((_progress.clamp(0.0, 1.0) * 100).round().toString());
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 92,
            height: 92,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary.withValues(alpha: 0.12),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: Text(
                _emojiFor(_extension),
                style: const TextStyle(fontSize: 40),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'جارٍ قراءة الملف...',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 6),
          Text(
            _fileName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _progress > 0 ? _progress.clamp(0.0, 1.0) : null,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _totalBytes != null
                ? '٪$percent • ${formatBytes(_totalBytes!)}'
                : '٪$percent',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'نقرأ الملف من جهازك على دفعات، فلا يهمّ حجمه. لا تغلق التطبيق أثناء القراءة.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          TextButton.icon(
            onPressed: _cancel,
            icon: const Icon(Icons.close_rounded),
            label: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  Widget _buildExtracting(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 92,
            height: 92,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary.withValues(alpha: 0.12),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: Text(
                _emojiFor(_extension),
                style: const TextStyle(fontSize: 40),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'جارٍ استخراج النص...',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 6),
          Text(
            '$_fileName • ${formatBytes(_fileSize)}',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          const LinearProgressIndicator(minHeight: 8),
          const SizedBox(height: 16),
          Text(
            'نجهّز الفصول وننظّف النص ونستخرج الكلمات. الكتب الكبيرة قد تحتاج بعض الوقت، ويمكنك الانتظار هنا حتى الانتهاء.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          TextButton.icon(
            onPressed: _cancel,
            icon: const Icon(Icons.close_rounded),
            label: const Text('إلغاء الاستيراد'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.errorContainer.withValues(alpha: 0.35),
              border: Border.all(color: scheme.error.withValues(alpha: 0.4)),
            ),
            child: Icon(Icons.error_outline_rounded, size: 42, color: scheme.error),
          ),
          const SizedBox(height: 18),
          Text(
            'تعذّر استيراد الملف',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
          ),
          if (_fileName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _fileName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          SurfaceBox(
            radius: 18,
            padding: const EdgeInsets.all(14),
            color: scheme.surfaceContainerLow,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: scheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.folder_open_rounded),
              label: const Text('اختر ملفًا آخر'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() => _stage = _ImportStage.idle);
              },
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('العودة إلى التعليمات'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extLabel = _extension.toUpperCase();
    final sample = _extractedText.length > 420
        ? '${_extractedText.substring(0, 420)}…'
        : _extractedText;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
      children: [
        Row(
          children: [
            Icon(Icons.check_circle_rounded, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'تم استخراج النص بنجاح',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SurfaceBox(
          radius: 20,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: scheme.primary.withValues(alpha: 0.12),
                ),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: Text(
                    _emojiFor(_extension),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _fileName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$extLabel • ${formatBytes(_fileSize)} • ${groupedNumber(_wordCount)} كلمة',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'بيانات الكتاب',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _titleController,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'عنوان الكتاب',
            hintText: 'اكتب عنوانًا يظهر على الغلاف وفي المكتبة',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _authorController,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'المؤلف',
            hintText: 'اتركه فارغًا ليُسجَّل «مؤلف غير معروف»',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<BookCategory>(
          initialValue: _category,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'التصنيف'),
          items: [
            for (final category in BookCategory.values)
              DropdownMenuItem<BookCategory>(
                value: category,
                child: Text(
                  '${category.emoji} ${category.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() => _category = value);
          },
        ),
        const SizedBox(height: 18),
        Text('معاينة من النص', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        SurfaceBox(
          radius: 18,
          padding: const EdgeInsets.all(14),
          color: scheme.surfaceContainerLow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sample,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.8,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'هذه معاينة مختصرة؛ سيُحفظ النص كاملًا داخل الكتاب.',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _adding ? null : _addToLibrary,
            style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
            icon: _adding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.library_add_check_rounded),
            label: Text(_adding ? 'جارٍ الإضافة...' : 'إضافة إلى المكتبة'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _adding ? null : _pickFile,
            icon: const Icon(Icons.folder_open_rounded),
            label: const Text('اختيار ملف آخر'),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'يمكنك حذف الكتاب المستورد لاحقًا من صفحة الكتاب، ولن يؤثر ذلك على الكتب الأخرى.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _FormatCard extends StatelessWidget {
  const _FormatCard({
    required this.emoji,
    required this.title,
    required this.description,
  });

  final String emoji;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SurfaceBox(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: scheme.primary.withValues(alpha: 0.1),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
