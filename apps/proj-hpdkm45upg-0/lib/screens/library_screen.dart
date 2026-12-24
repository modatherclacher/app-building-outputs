import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';
import 'search_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key, required this.state});

  final AppState state;

  String _countLabel(int count) {
    if (count == 1) return 'كتاب واحد';
    if (count == 2) return 'كتابان';
    if (count >= 3 && count <= 10) return 'كتب';
    return 'كتابًا';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final selected = state.libraryCategory;
        final books = selected == null
            ? state.books
            : state.books.where((b) => b.category == selected).toList();
        final importedShown = books.where((b) => b.isImported).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('المكتبة'),
            actions: [
              IconButton(
                tooltip: 'البحث في المكتبة',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SearchScreen(state: state),
                    ),
                  );
                },
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  CategoryStrip(
                    selected: selected,
                    onSelected: (category) {
                      HapticFeedback.selectionClick();
                      state.setLibraryCategory(category);
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selected == null ? 'كل الكتب' : selected.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${arNum(books.length)} ${_countLabel(books.length)}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (importedShown > 0)
                              Text(
                                'منها ${arNum(importedShown)} مستورد',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: books.isEmpty
                        ? EmptyState(
                            icon: Icons.auto_stories_outlined,
                            title: 'لا توجد كتب في هذا التصنيف بعد',
                            message:
                                'جرّب تصنيفًا آخر، أو أضف كتابك الخاص من ملف PDF أو EPUB أو TXT.',
                            actionLabel: 'عرض كل الكتب',
                            actionIcon: Icons.grid_view_rounded,
                            onAction: () => state.setLibraryCategory(null),
                          )
                        : BooksGrid(
                            books: books,
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            onTap: (book) {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BookDetailsScreen(
                                    state: state,
                                    bookId: book.id,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
