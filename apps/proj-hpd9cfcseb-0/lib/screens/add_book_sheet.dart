import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../scope.dart';
import '../widgets/book_cover.dart';
import 'book_details_screen.dart';

Future<void> openAddBookFlow(BuildContext context) async {
  final book = await showAddBookSheet(context);
  if (book == null || !context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BookDetailsScreen(bookId: book.id),
    ),
  );
}

Future<Book?> showAddBookSheet(BuildContext context) {
  return showModalBottomSheet<Book?>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.92,
          ),
          child: const AddBookSheet(),
        ),
      );
    },
  );
}

class AddBookSheet extends StatefulWidget {
  const AddBookSheet({super.key});

  @override
  State<AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends State<AddBookSheet> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _textController = TextEditingController();

  String _category = 'رواية';
  int _paletteIndex = 0;
  String? _titleError;
  String? _textError;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Book get _previewBook {
    final title = _titleController.text.trim();
    final author = _authorController.text.trim();
    return Book(
      id: 'preview',
      title: title.isEmpty ? 'عنوان كتابك' : title,
      author: author.isEmpty ? 'اسم المؤلف' : author,
      category: _category,
      description: '',
      coverColors: LibraryData.coverPalettes[_paletteIndex],
      pages: const [''],
      audioSeconds: 0,
      audioChapters: const [],
      year: '',
    );
  }

  void _submit() {
    final title = _titleController.text.trim();
    final text = _textController.text.trim();
    String? titleError;
    String? textError;
    if (title.isEmpty) titleError = 'اكتب عنوانًا للكتاب';
    if (text.isEmpty) {
      textError = 'أضف نص الكتاب لتتمكن من قراءته';
    } else if (text.length < 20) {
      textError = 'أضف نصًا أطول قليلًا ليبدأ الكتاب';
    }
    if (titleError != null || textError != null) {
      setState(() {
        _titleError = titleError;
        _textError = textError;
      });
      return;
    }

    final store = LibraryScope.read(context);
    final book = store.addUserBook(
      title: title,
      author: _authorController.text,
      category: _category,
      text: text,
      coverColors: LibraryData.coverPalettes[_paletteIndex],
    );
    Navigator.of(context).pop(book);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final categories =
        LibraryData.categories.where((category) => category != 'الكل').toList();

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.library_add_outlined,
                  color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أضف كتابك', style: theme.textTheme.titleLarge),
                  Text(
                    'كتابك يبقى داخل مكتبتك الخاصة',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: SizedBox(
            width: 86,
            child: BookCover(book: _previewBook),
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _titleController,
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            setState(() => _titleError = null);
          },
          decoration: InputDecoration(
            labelText: 'عنوان الكتاب',
            hintText: 'مثل: رحلتي إلى المدينة',
            errorText: _titleError,
            prefixIcon: const Icon(Icons.menu_book_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _authorController,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'المؤلف',
            hintText: 'اتركه فارغًا إن لم تعرف المؤلف',
            prefixIcon: Icon(Icons.edit_outlined),
          ),
        ),
        const SizedBox(height: 18),
        Text('التصنيف', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in categories)
              ChoiceChip(
                label: Text(category),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text('لون الغلاف', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < LibraryData.coverPalettes.length; i++)
              Semantics(
                button: true,
                selected: _paletteIndex == i,
                label: 'لون الغلاف ${i + 1}',
                child: InkWell(
                  onTap: () => setState(() => _paletteIndex = i),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: LibraryData.coverPalettes[i],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: _paletteIndex == i
                            ? scheme.onSurface
                            : scheme.outlineVariant,
                        width: _paletteIndex == i ? 3 : 1,
                      ),
                    ),
                    child: _paletteIndex == i
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _textController,
          minLines: 5,
          maxLines: 9,
          textAlignVertical: TextAlignVertical.top,
          onChanged: (_) {
            if (_textError != null) setState(() => _textError = null);
          },
          decoration: InputDecoration(
            labelText: 'نص الكتاب',
            hintText:
                'الصق نص الكتاب هنا. اترك سطرًا فارغًا بين الفقرات، وسنقسمه إلى صفحات تلقائيًا.',
            alignLabelWithHint: true,
            errorText: _textError,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'سيُقسم النص إلى صفحات تلقائيًا، ويمكنك تعديل إعدادات القراءة في أي وقت.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('أضف إلى المكتبة'),
          ),
        ),
      ],
    );
  }
}
