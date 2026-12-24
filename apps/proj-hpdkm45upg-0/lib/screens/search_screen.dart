import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _inText = false;
  String _query = '';

  static const List<String> _suggestions = [
    'ألف ليلة وليلة',
    'كليلة ودمنة',
    'ابن المقفع',
    'نجيب محفوظ',
    'شعر',
    'فلسفة',
    'رحلات',
    'مقالات',
    'علم النفس',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    setState(() => _query = value.trim());
  }

  void _useSuggestion(String term) {
    HapticFeedback.selectionClick();
    _controller.text = term;
    _controller.selection =
        TextSelection.collapsed(offset: term.length);
    _applyQuery(term);
  }

  void _clear() {
    _controller.clear();
    _applyQuery('');
  }

  String _resultLabel(int count) {
    if (count == 0) return 'لا نتائج';
    if (count == 1) return 'نتيجة واحدة';
    if (count == 2) return 'نتيجتان';
    if (count >= 3 && count <= 10) return 'نتائج';
    return 'نتيجة';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 66,
        titleSpacing: 8,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _applyQuery,
          style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
          decoration: InputDecoration(
            hintText: 'ابحث عن كتاب أو مؤلف أو موضوع...',
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'مسح البحث',
                    onPressed: _clear,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        actions: const [SizedBox(width: 8)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: AnimatedBuilder(
            animation: widget.state,
            builder: (context, _) {
              final List<Book> results = _query.isEmpty
                  ? const <Book>[]
                  : searchBooks(
                      widget.state.books,
                      _query,
                      inText: _inText,
                    );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Row(
                      children: [
                        FilterChip(
                          avatar: Icon(
                            Icons.manage_search_rounded,
                            size: 18,
                            color: _inText
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                          label: const Text('البحث داخل النصوص'),
                          selected: _inText,
                          onSelected: (value) {
                            HapticFeedback.selectionClick();
                            setState(() => _inText = value);
                          },
                        ),
                      ],
                    ),
                  ),
                  if (_query.isEmpty)
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                        children: [
                          Text(
                            'اقتراحات للبحث',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final term in _suggestions)
                                ActionChip(
                                  label: Text(term),
                                  onPressed: () => _useSuggestion(term),
                                ),
                            ],
                          ),
                          const SizedBox(height: 26),
                          SurfaceBox(
                            color: scheme.surfaceContainerLow,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.lightbulb_outline_rounded,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _inText
                                        ? 'البحث داخل النصوص يشمل عناوين الفصول ونصوص الكتب كاملة، وقد يستغرق لحظات مع الكتب الكبيرة.'
                                        : 'يعثر البحث على الكتب بالعنوان أو المؤلف أو التصنيف. فعّل «البحث داخل النصوص» للبحث في كلمات الكتب نفسها.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _inText
                                  ? 'نتائج البحث داخل النصوص'
                                  : 'نتائج البحث',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            _resultLabel(results.length),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: results.isEmpty
                          ? EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'لا توجد نتائج',
                              message:
                                  'لم نعثر على كتب تطابق «$_query». جرّب كلمات أقل، أو فعّل البحث داخل النصوص، أو امسح البحث وابدأ من جديد.',
                              actionLabel: 'مسح البحث',
                              actionIcon: Icons.close_rounded,
                              onAction: _clear,
                            )
                          : BooksGrid(
                              books: results,
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              onTap: (book) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => BookDetailsScreen(
                                      state: widget.state,
                                      bookId: book.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
