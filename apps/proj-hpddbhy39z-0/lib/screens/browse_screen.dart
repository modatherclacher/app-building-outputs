import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../widgets/book_card.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';
import 'search_screen.dart';

enum _SortOption { rating, newest, title, longest }

extension on _SortOption {
  String get label {
    switch (this) {
      case _SortOption.rating:
        return 'الأعلى تقييمًا';
      case _SortOption.newest:
        return 'الأحدث إضافة';
      case _SortOption.title:
        return 'أبجديًا';
      case _SortOption.longest:
        return 'الأطول قراءة';
    }
  }

  IconData get icon {
    switch (this) {
      case _SortOption.rating:
        return Icons.star_rounded;
      case _SortOption.newest:
        return Icons.new_releases_outlined;
      case _SortOption.title:
        return Icons.sort_by_alpha_rounded;
      case _SortOption.longest:
        return Icons.hourglass_bottom_rounded;
    }
  }
}

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({
    super.key,
    this.initialCategory,
    this.initialKind,
    this.favoritesOnly = false,
    this.downloadedOnly = false,
    this.completedOnly = false,
  });

  final LibraryCategory? initialCategory;
  final BookKind? initialKind;
  final bool favoritesOnly;
  final bool downloadedOnly;
  final bool completedOnly;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  late LibraryCategory? _category = widget.initialCategory;
  late BookKind? _kind = widget.initialKind;
  _SortOption _sort = _SortOption.rating;

  bool get _isSpecial =>
      widget.favoritesOnly || widget.downloadedOnly || widget.completedOnly;

  void _openBook(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  String _resolvedTitle() {
    if (widget.favoritesOnly) return 'المفضلة';
    if (widget.downloadedOnly) return 'الكتب المحمّلة';
    if (widget.completedOnly) return 'كتب أنهيتها';
    final category = _category;
    if (category != null) return category.label;
    switch (_kind) {
      case null:
        return 'كل المكتبة';
      case BookKind.text:
        return 'الكتب';
      case BookKind.audio:
        return 'الكتب الصوتية';
      case BookKind.podcast:
        return 'بودكاست';
    }
  }

  double _lengthOf(Book book) => book.hasText
      ? book.readingMinutes * 60.0
      : book.listenSeconds.toDouble();

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final List<Book> books;
    if (widget.favoritesOnly) {
      books = controller.favoriteBooks.toList();
    } else if (widget.downloadedOnly) {
      books = controller.downloadedBooks.toList();
    } else if (widget.completedOnly) {
      books = controller.completedBooks.toList();
    } else {
      books = controller.search('', kind: _kind, category: _category);
    }

    switch (_sort) {
      case _SortOption.rating:
        books.sort((a, b) => b.rating.compareTo(a.rating));
      case _SortOption.newest:
        books.sort((a, b) {
          final order = b.createdOrder.compareTo(a.createdOrder);
          return order != 0 ? order : b.rating.compareTo(a.rating);
        });
      case _SortOption.title:
        books.sort((a, b) => a.title.compareTo(b.title));
      case _SortOption.longest:
        books.sort((a, b) => _lengthOf(b).compareTo(_lengthOf(a)));
    }

    final title = _resolvedTitle();
    final countLabel =
        '${arDigits(books.length)} ${books.length == 1 ? 'كتاب' : 'كتب'}';

    return Scaffold(
      appBar: ScreenTopBar(
        title: title,
        subtitle: countLabel,
        actions: [
          IconButton(
            tooltip: 'البحث في المكتبة',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SearchScreen(
                    initialKind: _kind,
                    initialCategory: _category,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.search_rounded),
          ),
          PopupMenuButton<_SortOption>(
            tooltip: 'ترتيب النتائج',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: _sort,
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (context) => [
              for (final option in _SortOption.values)
                PopupMenuItem<_SortOption>(
                  value: option,
                  child: Row(
                    children: [
                      Icon(
                        option.icon,
                        size: 19,
                        color: option == _sort
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(option.label)),
                      if (option == _sort)
                        Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_isSpecial) _buildFilters(context),
          Expanded(
            child: books.isEmpty
                ? _buildEmpty(context)
                : BookGrid(books: books, onTap: _openBook),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _kindChip(null, 'الكل'),
                _kindChip(BookKind.text, 'كتب'),
                _kindChip(BookKind.audio, 'صوتيات'),
                _kindChip(BookKind.podcast, 'بودكاست'),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _categoryChip(null, 'كل التصنيفات'),
                for (final category in LibraryCategory.values)
                  _categoryChip(
                    category,
                    '${category.emoji} ${category.label}',
                  ),
              ],
            ),
          ),
        ],
      ),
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

  Widget _buildEmpty(BuildContext context) {
    if (widget.favoritesOnly) {
      return EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'لا توجد كتب في المفضلة',
        message: 'اضغط على القلب في أي كتاب ليظهر هنا وتعود إليه متى شئت.',
        actionLabel: 'استكشف المكتبة',
        onAction: _openAllBooks,
      );
    }
    if (widget.downloadedOnly) {
      return EmptyState(
        icon: Icons.download_for_offline_outlined,
        title: 'لم تحمّل أي كتاب بعد',
        message:
            'استخدم زر التحميل في صفحة الكتاب أو في المشغّل لتجد أعمالك هنا دون اتصال.',
        actionLabel: 'استكشف المكتبة',
        onAction: _openAllBooks,
      );
    }
    if (widget.completedOnly) {
      return EmptyState(
        icon: Icons.task_alt_rounded,
        title: 'لم تُكمل كتابًا بعد',
        message:
            'عندما تصل إلى آخر صفحة من كتاب، سيظهر هنا مع احتفال صغير بإنجازك.',
        actionLabel: 'ابدأ القراءة',
        onAction: _openAllBooks,
      );
    }
    return EmptyState(
      icon: Icons.menu_book_rounded,
      title: 'لا كتب في هذا الاختيار',
      message: 'جرّب تصنيفًا آخر أو اعرض كل المكتبة لتكتشف أعمالًا جديدة.',
      actionLabel: 'عرض كل المكتبة',
      onAction: () {
        setState(() {
          _kind = null;
          _category = null;
        });
      },
    );
  }

  void _openAllBooks() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const BrowseScreen()),
    );
  }
}
