import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../widgets/book_card.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.initialQuery = '',
    this.initialKind,
    this.initialCategory,
  });

  final String initialQuery;
  final BookKind? initialKind;
  final LibraryCategory? initialCategory;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _queryController =
      TextEditingController(text: widget.initialQuery);
  late BookKind? _kind = widget.initialKind;
  late LibraryCategory? _category = widget.initialCategory;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _kind != null ||
      _category != null ||
      _queryController.text.trim().isNotEmpty;

  void _resetFilters() {
    _queryController.clear();
    setState(() {
      _kind = null;
      _category = null;
    });
  }

  void _openBook(Book book) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final results = controller.search(
      _queryController.text,
      kind: _kind,
      category: _category,
    );

    return Scaffold(
      appBar: const ScreenTopBar(
        title: 'البحث',
        subtitle: 'ابحث بالعنوان أو المؤلف أو الموضوع',
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: TextField(
                controller: _queryController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'ابحث عن كتاب، مؤلف، أو موضوع...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _queryController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: () {
                            _queryController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            _buildFilterRow(
              children: [
                _kindChip(null, 'الكل'),
                _kindChip(BookKind.text, 'كتب'),
                _kindChip(BookKind.audio, 'صوتيات'),
                _kindChip(BookKind.podcast, 'بودكاست'),
              ],
            ),
            const SizedBox(height: 6),
            _buildFilterRow(
              children: [
                _categoryChip(null, 'كل التصنيفات'),
                for (final category in LibraryCategory.values)
                  _categoryChip(category, '${category.emoji} ${category.label}'),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'النتائج: ${arDigits(results.length)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (_hasActiveFilters)
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('مسح الكل'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? SingleChildScrollView(
                      child: EmptyState(
                        compact: true,
                        icon: Icons.search_off_rounded,
                        title: 'لا نتائج مطابقة',
                        message:
                            'جرّب كلمات أقل أو أزل بعض عوامل التصفية، فربما يختبئ كتابك تحت اسم آخر.',
                        actionLabel: 'مسح البحث والفلاتر',
                        onAction: _resetFilters,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(top: 4, bottom: 28),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final book = results[index];
                        return BookListTile(
                          book: book,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          onTap: () => _openBook(book),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow({required List<Widget> children}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: children),
    );
  }

  Widget _kindChip(BookKind? kind, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _kind == kind,
        onSelected: (_) => setState(() => _kind = kind),
      ),
    );
  }

  Widget _categoryChip(LibraryCategory? category, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(label, textDirection: TextDirection.rtl),
        selected: _category == category,
        onSelected: (_) => setState(() => _category = category),
      ),
    );
  }
}
