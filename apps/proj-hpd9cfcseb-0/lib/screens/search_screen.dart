import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../widgets/book_card.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openDetails(Book book) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  void _setQuery(String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() => _query = value);
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
  }

  void _clearQuery() {
    _controller.clear();
    setState(() => _query = '');
  }

  void _clearAll() {
    _controller.clear();
    setState(() {
      _query = '';
      _category = null;
    });
    FocusScope.of(context).unfocus();
  }

  List<Book> _search(LibraryStore store) {
    final category = _category;
    final tokens = normalizeArabic(_query)
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    return store.books.where((book) {
      if (category != null && book.category != category) return false;
      if (tokens.isEmpty) return true;
      final haystack = normalizeArabic(
        '${book.title} ${book.author} ${book.category} ${book.description} ${book.year}',
      );
      return tokens.every(haystack.contains);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasFilter = _query.trim().isNotEmpty || _category != null;
    final results = hasFilter ? _search(store) : const <Book>[];
    final authors = store.authors.take(8).toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Text('البحث', style: theme.textTheme.headlineSmall),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchBar(
              controller: _controller,
              hintText: 'ابحث عن كتاب أو مؤلف',
              leading: const Icon(Icons.search_rounded),
              trailing: [
                if (_query.isNotEmpty)
                  IconButton(
                    tooltip: 'مسح البحث',
                    onPressed: _clearQuery,
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor:
                  WidgetStatePropertyAll(scheme.surfaceContainerHigh),
              side: WidgetStatePropertyAll(
                BorderSide(color: scheme.outlineVariant),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 12),
              ),
              textStyle: WidgetStatePropertyAll(theme.textTheme.bodyLarge),
              hintStyle: WidgetStatePropertyAll(
                theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: const Text('كل التصنيفات'),
                    selected: _category == null,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _category = null);
                    },
                  ),
                ),
                for (final category
                    in LibraryData.categories.where((item) => item != 'الكل'))
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (selected) {
                        HapticFeedback.selectionClick();
                        setState(() => _category = selected ? category : null);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: hasFilter
                ? _SearchResults(
                    results: results,
                    query: _query.trim(),
                    onOpen: _openDetails,
                    onClear: _clearAll,
                  )
                : _SearchDiscovery(
                    authors: authors,
                    suggestions: store.featuredBooks,
                    onAuthor: _setQuery,
                    onCategory: (category) {
                      HapticFeedback.selectionClick();
                      setState(() => _category = category);
                    },
                    onOpen: _openDetails,
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.results,
    required this.query,
    required this.onOpen,
    required this.onClear,
  });

  final List<Book> results;
  final String query;
  final ValueChanged<Book> onOpen;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'لا توجد نتائج',
        message: query.isEmpty
            ? 'لا توجد كتب في هذا التصنيف بعد. جرّب تصنيفًا آخر.'
            : 'لم نعثر على ما يطابق «$query». جرّب كلمات أقل أو تحقق من الإملاء.',
        actionLabel: 'مسح البحث',
        actionIcon: Icons.close_rounded,
        onAction: onClear,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'نتائج البحث',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                '${arabicDigits(results.length)} كتاب',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            gridDelegate: bookGridDelegate(context),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final book = results[index];
              return BookCard(book: book, onTap: () => onOpen(book));
            },
          ),
        ),
      ],
    );
  }
}

class _SearchDiscovery extends StatelessWidget {
  const _SearchDiscovery({
    required this.authors,
    required this.suggestions,
    required this.onAuthor,
    required this.onCategory,
    required this.onOpen,
  });

  final List<String> authors;
  final List<Book> suggestions;
  final ValueChanged<String> onAuthor;
  final ValueChanged<String> onCategory;
  final ValueChanged<Book> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final categories =
        LibraryData.categories.where((category) => category != 'الكل').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Text('ابحث عن مؤلف', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final author in authors)
              ActionChip(
                avatar: Icon(
                  Icons.person_outline_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                label: Text(author),
                onPressed: () => onAuthor(author),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Text('تصفح بحسب التصنيف', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in categories)
              ChoiceChip(
                label: Text(category),
                selected: false,
                onSelected: (_) => onCategory(category),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Text('مقترحات لك', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        BookStrip(
          books: suggestions,
          onTap: onOpen,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
