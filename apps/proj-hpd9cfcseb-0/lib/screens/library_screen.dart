import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'add_book_sheet.dart';
import 'book_details_screen.dart';
import 'reader_screen.dart';
import 'settings_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _category = 'الكل';

  void _openDetails(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  void _continueReading(LibraryStore store, Book book) {
    HapticFeedback.selectionClick();
    final startPage = store.progressOf(book.id)?.pageIndex ?? 0;
    store.openBook(book.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(book: book, initialPage: startPage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final latest = store.latestInProgress;
    final featured = store.featuredBooks;
    final books = _category == 'الكل'
        ? store.books
        : store.books.where((book) => book.category == _category).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('مكتبتي'),
            actions: [
              IconButton(
                tooltip: 'إضافة كتاب',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  openAddBookFlow(context);
                },
                icon: const Icon(Icons.add_rounded),
              ),
              IconButton(
                tooltip: 'الإعدادات',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: latest == null
                  ? _WelcomeCard(
                      onStart: () {
                        if (featured.isNotEmpty) {
                          _continueReading(store, featured.first);
                        }
                      },
                    )
                  : _ContinueCard(
                      book: latest.key,
                      progress: latest.value,
                      ratio: store.completionRatio(latest.key.id),
                      onContinue: () => _continueReading(store, latest.key),
                      onDetails: () => _openDetails(latest.key),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: Text('تصفح التصنيفات', style: theme.textTheme.titleLarge),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final category in LibraryData.categories)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _category = category);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_category == 'الكل') ...[
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'مختارات المكتبة',
                subtitle: 'كلاسيكيات عربية تبدأ بها رحلتك',
              ),
            ),
            SliverToBoxAdapter(
              child: BookStrip(
                books: featured,
                onTap: _openDetails,
              ),
            ),
          ],
          SliverToBoxAdapter(
            child: SectionHeader(
              title: _category == 'الكل' ? 'كل الكتب' : 'كتب $_category',
              subtitle: '${arabicDigits(books.length)} كتاب',
              trailing: _category == 'الكل'
                  ? null
                  : TextButton(
                      onPressed: () => setState(() => _category = 'الكل'),
                      child: const Text('عرض الكل'),
                    ),
            ),
          ),
          if (books.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'لا توجد كتب في هذا التصنيف',
                  message: 'جرّب تصنيفًا آخر أو أضف كتابك الخاص إلى المكتبة.',
                  actionLabel: 'أضف كتابًا',
                  actionIcon: Icons.add_rounded,
                  onAction: () => openAddBookFlow(context),
                ),
              ),
            )
          else
            SliverBookGrid(
              books: books,
              onTap: _openDetails,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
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
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.library_add_outlined,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'هل لديك كتاب تحبه؟',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'أضف نصه إلى مكتبتك، وسنحوّله إلى صفحات أنيقة تقرؤها مع بقية كتبك.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        openAddBookFlow(context);
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('أضف كتابًا'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer.withValues(alpha: 0.85),
            scheme.surfaceContainerHigh,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'أهلًا بك في مكتبتك',
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'كلاسيكيات عربية خالدة في جيبك: اقرأ، استمع، واحتفظ بما تحب على رفوفك.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.menu_book_rounded),
            label: const Text('ابدأ القراءة'),
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.book,
    required this.progress,
    required this.ratio,
    required this.onContinue,
    required this.onDetails,
  });

  final Book book;
  final ReadingProgress progress;
  final double ratio;
  final VoidCallback onContinue;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final safeRatio = ratio.clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(22),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 76, child: BookCover(book: book, radius: 12)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_stories_rounded,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'متابعة القراءة',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: safeRatio,
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${arabicDigits((safeRatio * 100).round())}٪',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'صفحة ${arabicDigits(progress.pageIndex + 1)} من ${arabicDigits(book.pageCount)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: onDetails,
                child: const Text('التفاصيل'),
              ),
              FilledButton.icon(
                onPressed: onContinue,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('تابع القراءة'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
