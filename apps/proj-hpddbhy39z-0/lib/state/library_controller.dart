import 'dart:collection';

import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';

class LibraryController extends ChangeNotifier {
  LibraryController({List<Book>? initialBooks})
      : _books = [...(initialBooks ?? createSeedLibrary())] {
    _nextOrder = _books.length;
    for (final book in _books) {
      if (book.createdOrder >= _nextOrder) {
        _nextOrder = book.createdOrder + 1;
      }
    }
    _shelves.add(
      Shelf(
        id: 'shelf_night',
        name: 'قراءات الليل',
        emoji: '🌙',
        bookIds: ['hayy', 'letter', 'poems'],
      ),
    );
  }

  final List<Book> _books;
  final Set<String> _favoriteIds = <String>{};
  final List<Shelf> _shelves = <Shelf>[];
  final Map<String, ReadingProgress> _progress = <String, ReadingProgress>{};
  final Set<String> _downloadedIds = <String>{};
  final Set<String> _completedIds = <String>{};
  late int _nextOrder;

  ReaderSettings _readerSettings = const ReaderSettings();
  ThemeMode _themeMode = ThemeMode.dark;

  UnmodifiableListView<Book> get books => UnmodifiableListView(_books);

  List<Book> get textBooks =>
      _books.where((book) => book.kind == BookKind.text).toList();

  List<Book> get audioBooks =>
      _books.where((book) => book.kind == BookKind.audio).toList();

  List<Book> get podcasts =>
      _books.where((book) => book.kind == BookKind.podcast).toList();

  List<Book> get favoriteBooks => _books
      .where((book) => _favoriteIds.contains(book.id))
      .toList(growable: false);

  List<Book> get downloadedBooks => _books
      .where((book) => _downloadedIds.contains(book.id))
      .toList(growable: false);

  List<Book> get completedBooks => _books
      .where((book) => _completedIds.contains(book.id))
      .toList(growable: false);

  UnmodifiableListView<Shelf> get shelves => UnmodifiableListView(_shelves);

  Set<String> get favoriteIds => UnmodifiableSetView(_favoriteIds);
  Set<String> get downloadedIds => UnmodifiableSetView(_downloadedIds);
  Set<String> get completedIds => UnmodifiableSetView(_completedIds);

  ReaderSettings get readerSettings => _readerSettings;
  ThemeMode get themeMode => _themeMode;

  int get _readCount => _progress.values.where((p) => p.percent > 0.01).length;

  int get startedBooksCount => _readCount;

  int get readingMinutesTotal {
    var total = 0;
    for (final entry in _progress.entries) {
      final book = bookById(entry.key);
      if (book == null) continue;
      total += (book.readingMinutes * entry.value.percent).round();
    }
    return total;
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير، اقرأ اليوم شيئًا جميلًا';
    if (hour < 17) return 'طاب يومك، هذه مكتبتك';
    return 'مساء الخير، وقت مثالي للقراءة';
  }

  Book? bookById(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);
  bool isDownloaded(String id) => _downloadedIds.contains(id);
  bool isCompleted(String id) => _completedIds.contains(id);

  ReadingProgress? progressFor(String id) => _progress[id];

  double progressPercent(String id) => _progress[id]?.percent ?? 0;

  List<Book> get continueReading {
    final entries = _progress.entries
        .where(
          (entry) =>
              entry.value.percent > 0.005 &&
              !_completedIds.contains(entry.key) &&
              bookById(entry.key)?.hasText == true,
        )
        .toList()
      ..sort((a, b) => b.value.updatedAt.compareTo(a.value.updatedAt));
    return [
      for (final entry in entries)
        if (bookById(entry.key) != null) bookById(entry.key)!,
    ];
  }

  List<Book> get recommended {
    final list = _books
        .where(
          (book) =>
              book.hasText &&
              !_completedIds.contains(book.id) &&
              !_favoriteIds.contains(book.id),
        )
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return list.take(10).toList();
  }

  List<Book> get popular {
    final list = _books.where((book) => book.hasText).toList()
      ..sort((a, b) {
        final rating = b.rating.compareTo(a.rating);
        if (rating != 0) return rating;
        return b.createdOrder.compareTo(a.createdOrder);
      });
    return list.take(5).toList();
  }

  List<Book> booksInCategory(LibraryCategory category) =>
      _books.where((book) => book.category == category).toList();

  List<Book> similarTo(Book book) {
    final list = _books
        .where(
          (item) =>
              item.id != book.id &&
              (item.category == book.category ||
                  item.tags.any(book.tags.contains)),
        )
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return list.take(8).toList();
  }

  List<Book> search(
    String query, {
    BookKind? kind,
    LibraryCategory? category,
  }) {
    final normalized = query.trim().toLowerCase();
    final terms = normalized.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final results = _books.where((book) {
      if (kind != null && book.kind != kind) return false;
      if (category != null && book.category != category) return false;
      if (terms.isEmpty) return true;
      final haystack = book.searchIndex;
      return terms.every(haystack.contains);
    }).toList();
    results.sort((a, b) {
      if (normalized.isNotEmpty) {
        final aStarts = a.title.toLowerCase().startsWith(normalized);
        final bStarts = b.title.toLowerCase().startsWith(normalized);
        if (aStarts != bStarts) return aStarts ? -1 : 1;
      }
      return b.rating.compareTo(a.rating);
    });
    return results;
  }

  bool toggleFavorite(String id) {
    final added = !_favoriteIds.contains(id);
    if (added) {
      _favoriteIds.add(id);
    } else {
      _favoriteIds.remove(id);
    }
    notifyListeners();
    return added;
  }

  void updateProgress(
    String bookId, {
    required double percent,
    required double scrollOffset,
  }) {
    final book = bookById(bookId);
    if (book == null || !book.hasText) return;
    final previous = _progress[bookId];
    final clamped = percent.clamp(0.0, 1.0).toDouble();
    final samePercent = previous != null &&
        (previous.percent - clamped).abs() < 0.0005 &&
        (previous.scrollOffset - scrollOffset).abs() < 1.0;
    if (samePercent) return;
    _progress[bookId] = ReadingProgress(
      percent: clamped,
      scrollOffset: scrollOffset,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  bool markCompleted(String bookId) {
    final book = bookById(bookId);
    if (book == null) return false;
    final newlyCompleted = _completedIds.add(bookId);
    final previous = _progress[bookId];
    _progress[bookId] = ReadingProgress(
      percent: 1,
      scrollOffset: previous?.scrollOffset ?? 0,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return newlyCompleted;
  }

  void resetProgress(String bookId) {
    _progress.remove(bookId);
    notifyListeners();
  }

  bool toggleDownload(String id) {
    final added = !_downloadedIds.contains(id);
    if (added) {
      _downloadedIds.add(id);
    } else {
      _downloadedIds.remove(id);
    }
    notifyListeners();
    return added;
  }

  Shelf createShelf(String name, String emoji) {
    final shelf = Shelf(
      id: 'shelf_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      emoji: emoji,
    );
    _shelves.insert(0, shelf);
    notifyListeners();
    return shelf;
  }

  Shelf? shelfById(String id) {
    for (final shelf in _shelves) {
      if (shelf.id == id) return shelf;
    }
    return null;
  }

  void deleteShelf(String id) {
    _shelves.removeWhere((shelf) => shelf.id == id);
    notifyListeners();
  }

  bool isInShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    return shelf?.bookIds.contains(bookId) ?? false;
  }

  bool toggleBookInShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return false;
    final added = !shelf.bookIds.contains(bookId);
    if (added) {
      shelf.bookIds.add(bookId);
    } else {
      shelf.bookIds.remove(bookId);
    }
    notifyListeners();
    return added;
  }

  void removeBookFromShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return;
    if (shelf.bookIds.remove(bookId)) notifyListeners();
  }

  List<Shelf> shelvesForBook(String bookId) => _shelves
      .where((shelf) => shelf.bookIds.contains(bookId))
      .toList(growable: false);

  Book addImportedBook({
    required String title,
    required String author,
    required LibraryCategory category,
    required List<BookChapter> chapters,
    required String formatLabel,
  }) {
    final cleanChapters = chapters
        .where((chapter) => chapter.body.trim().isNotEmpty)
        .toList(growable: false);
    final id = 'imported_${DateTime.now().microsecondsSinceEpoch}';
    final book = Book(
      id: id,
      title: title.trim().isEmpty ? 'كتاب بلا عنوان' : title.trim(),
      author: author.trim().isEmpty ? 'مؤلف غير معروف' : author.trim(),
      category: category,
      kind: BookKind.text,
      description:
          'كتاب مستورد من ملف $formatLabel. يُعرض داخل القارئ كنص عربي متصل، ويمكنك تعديل حجم الخط والمظهر وحفظ موضع القراءة.',
      coverStyle: id.codeUnits.fold<int>(0, (sum, unit) => sum + unit) %
          _coverCount,
      glyph: category.emoji,
      rating: 4.5,
      year: 'مكتبتي',
      chapters: cleanChapters,
      tags: ['مستورد', formatLabel, 'ملفاتي'],
      imported: true,
      formatLabel: formatLabel,
      createdOrder: _nextOrder++,
    );
    _books.insert(0, book);
    notifyListeners();
    return book;
  }

  /// Kept as a plain number so this controller does not depend on UI palettes.
  int get _coverCount => 13;

  void removeImportedBook(String id) {
    final book = bookById(id);
    if (book == null || !book.imported) return;
    _books.removeWhere((item) => item.id == id);
    _favoriteIds.remove(id);
    _downloadedIds.remove(id);
    _completedIds.remove(id);
    _progress.remove(id);
    for (final shelf in _shelves) {
      shelf.bookIds.remove(id);
    }
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setReaderFontSize(double value) {
    final next = value.clamp(15.0, 34.0).toDouble();
    if (next == _readerSettings.fontSize) return;
    _readerSettings = _readerSettings.copyWith(fontSize: next);
    notifyListeners();
  }

  void setReaderLineHeight(double value) {
    final next = value.clamp(1.4, 2.5).toDouble();
    if (next == _readerSettings.lineHeight) return;
    _readerSettings = _readerSettings.copyWith(lineHeight: next);
    notifyListeners();
  }

  void setReaderFont(ReaderFont font) {
    if (_readerSettings.font == font) return;
    _readerSettings = _readerSettings.copyWith(font: font);
    notifyListeners();
  }

  void setReaderTheme(ReaderTheme theme) {
    if (_readerSettings.theme == theme) return;
    _readerSettings = _readerSettings.copyWith(theme: theme);
    notifyListeners();
  }

  void setReaderJustify(bool justify) {
    if (_readerSettings.justify == justify) return;
    _readerSettings = _readerSettings.copyWith(justify: justify);
    notifyListeners();
  }

  void resetReaderSettings() {
    _readerSettings = const ReaderSettings();
    notifyListeners();
  }
}
