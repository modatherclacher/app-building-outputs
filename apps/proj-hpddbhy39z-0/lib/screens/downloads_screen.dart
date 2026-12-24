import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../widgets/book_card.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';
import 'browse_screen.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  void _removeDownload(BuildContext context, Book book) {
    final controller = LibraryScope.read(context);
    controller.toggleDownload(book.id);
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تمت إزالة «${book.title}» من المحمّل.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final books = controller.downloadedBooks;

    return Scaffold(
      appBar: ScreenTopBar(
        title: 'الكتب المحمّلة',
        subtitle: '${arDigits(books.length)} ${books.length == 1 ? 'عمل محفوظ' : 'أعمال محفوظة'} للاستخدام دون اتصال',
      ),
      body: books.isEmpty
          ? EmptyState(
              icon: Icons.download_for_offline_outlined,
              title: 'لا توجد كتب محمّلة',
              message:
                  'احفظ ما تحب من الكتب والصوتيات لتجده هنا في أي وقت، حتى دون اتصال بالإنترنت.',
              actionLabel: 'تصفح المكتبة',
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BrowseScreen(),
                  ),
                );
              },
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colors.secondary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.offline_pin_rounded,
                          color: colors.secondary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'محفوظة على جهازك ومتاحة لك للقراءة والاستماع في أي وقت.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.only(top: 8, bottom: 28),
                    itemCount: books.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return BookListTile(
                        book: book,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        onTap: () => _openBook(context, book),
                        trailing: IconButton(
                          tooltip: 'إزالة من المحمّل',
                          onPressed: () => _removeDownload(context, book),
                          icon: Icon(
                            Icons.download_done_rounded,
                            color: colors.primary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
