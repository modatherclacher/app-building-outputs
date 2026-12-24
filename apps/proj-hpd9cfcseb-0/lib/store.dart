import 'dart:async';

import 'package:flutter/material.dart';

import 'data/library_data.dart';
import 'models.dart';

class LibraryStore extends ChangeNotifier {
  LibraryStore() {
    _seedLibrary();
  }

  final List<Book> _books = [...LibraryData.books];
  final List<Shelf> _shelves = [];
  final Set<String> _favorites = {};
  final Map<String, ReadingProgress> _progress = {};
  final Set<String> _downloadedBooks = {};
  final Set<String> _downloadedAudio = {};
  final Map<String, Duration> _audioPositions = {};
  final Set<String> _completedAudio = {};

  late final List<AudioTrack> _tracks = [
    for (final book in LibraryData.books)
      if (book.hasAudio)
        AudioTrack(
          id: 'audio-${book.id}',
          bookId: book.id,
          title: book.title,
          author: book.author,
          description: book.description,
          durationSeconds: book.audioSeconds,
          coverColors: book.coverColors,
          kind: AudioKind.audiobook,
          chapters: book.audioChapters,
        ),
    ...LibraryData.podcasts,
  ];

  int _selectedTab = 0;
  int _userBookCounter = 1;
  int _shelfCounter = 1;

  ThemeMode _themeMode = ThemeMode.dark;
  double _readerFontSize = 20;
  double _readerLineHeight = 1.9;
  ReaderFont _readerFont = ReaderFont.naskh;

  Timer? _audioTimer;
  AudioTrack? _currentTrack;
  bool _isPlaying = false;
  Duration _audioPosition = Duration.zero;
  double _audioSpeed = 1;

  void _seedLibrary() {
    final now = DateTime.now();
    _progress['rihlat-ibn-battuta'] = ReadingProgress(
      bookId: 'rihlat-ibn-battuta',
      pageIndex: 2,
      updatedAt: now.subtract(const Duration(hours: 2)),
    );
    _progress['the-prophet'] = ReadingProgress(
      bookId: 'the-prophet',
      pageIndex: 1,
      updatedAt: now.subtract(const Duration(days: 1)),
    );
    _favorites
        .addAll(['the-prophet', 'al-ajnihah-al-mutakassirah', 'shawqiyyat']);
    _shelves.add(
      Shelf(
        id: 'shelf-winter',
        name: 'قائمة الشتاء',
        bookIds: ['muqaddimah', 'al-bukhala', 'the-prophet'],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Library and navigation
  // ---------------------------------------------------------------------------

  List<Book> get books => List.unmodifiable(_books);

  List<Book> get userBooks => _books.where((book) => book.userAdded).toList();

  List<Book> get featuredBooks {
    const ids = [
      'muqaddimah',
      'al-ajnihah-al-mutakassirah',
      'the-prophet',
      'rihlat-ibn-battuta',
      'shawqiyyat',
      'al-bukhala',
    ];
    final result = <Book>[];
    for (final id in ids) {
      final book = bookById(id);
      if (book != null) result.add(book);
    }
    return result;
  }

  Book? bookById(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  int get selectedTab => _selectedTab;

  void setTab(int index) {
    if (index == _selectedTab) return;
    _selectedTab = index.clamp(0, 3);
    notifyListeners();
  }

  List<String> get authors {
    final names = <String>{};
    for (final book in _books) {
      if (!book.userAdded && book.author != 'تراث شعبي') names.add(book.author);
    }
    return names.toList();
  }

  // ---------------------------------------------------------------------------
  // Reading progress
  // ---------------------------------------------------------------------------

  ReadingProgress? progressOf(String bookId) => _progress[bookId];

  bool isCompleted(String bookId) => _progress[bookId]?.completed ?? false;

  double completionRatio(String bookId) {
    final book = bookById(bookId);
    final progress = _progress[bookId];
    if (book == null || progress == null || book.pageCount == 0) return 0;
    if (progress.completed) return 1;
    return (progress.pageIndex / book.pageCount).clamp(0.0, 0.99);
  }

  List<MapEntry<Book, ReadingProgress>> get inProgress {
    final entries = _progress.values.where((p) => !p.completed).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final result = <MapEntry<Book, ReadingProgress>>[];
    for (final progress in entries) {
      final book = bookById(progress.bookId);
      if (book != null) result.add(MapEntry(book, progress));
    }
    return result;
  }

  MapEntry<Book, ReadingProgress>? get latestInProgress {
    final list = inProgress;
    return list.isEmpty ? null : list.first;
  }

  List<MapEntry<Book, ReadingProgress>> get completedEntries {
    final entries = _progress.values.where((p) => p.completed).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final result = <MapEntry<Book, ReadingProgress>>[];
    for (final progress in entries) {
      final book = bookById(progress.bookId);
      if (book != null) result.add(MapEntry(book, progress));
    }
    return result;
  }

  void openBook(String bookId) {
    if (bookById(bookId) == null) return;
    final existing = _progress[bookId];
    if (existing == null) {
      _progress[bookId] = ReadingProgress(bookId: bookId);
    } else {
      existing.updatedAt = DateTime.now();
    }
    notifyListeners();
  }

  void savePage(String bookId, int pageIndex) {
    final book = bookById(bookId);
    if (book == null || book.pageCount == 0) return;
    final progress = _progress[bookId] ?? ReadingProgress(bookId: bookId);
    progress.pageIndex = pageIndex.clamp(0, book.pageCount - 1);
    progress.updatedAt = DateTime.now();
    _progress[bookId] = progress;
    notifyListeners();
  }

  void markCompleted(String bookId) {
    final book = bookById(bookId);
    if (book == null) return;
    final progress = _progress[bookId] ?? ReadingProgress(bookId: bookId);
    progress.pageIndex = book.pageCount > 0 ? book.pageCount - 1 : 0;
    progress.completed = true;
    progress.updatedAt = DateTime.now();
    _progress[bookId] = progress;
    notifyListeners();
  }

  void restartBook(String bookId) {
    if (bookById(bookId) == null) return;
    _progress[bookId] = ReadingProgress(
      bookId: bookId,
      pageIndex: 0,
      completed: false,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Favorites, shelves and offline copies
  // ---------------------------------------------------------------------------

  bool isFavorite(String bookId) => _favorites.contains(bookId);

  void toggleFavorite(String bookId) {
    if (bookById(bookId) == null) return;
    if (!_favorites.remove(bookId)) _favorites.add(bookId);
    notifyListeners();
  }

  List<Book> get favoriteBooks {
    final result = <Book>[];
    for (final id in _favorites.toList().reversed) {
      final book = bookById(id);
      if (book != null) result.add(book);
    }
    return result;
  }

  List<Shelf> get shelves => List.unmodifiable(_shelves);

  Shelf? shelfById(String id) {
    for (final shelf in _shelves) {
      if (shelf.id == id) return shelf;
    }
    return null;
  }

  List<Book> booksOnShelf(String shelfId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return const [];
    final result = <Book>[];
    for (final id in shelf.bookIds) {
      final book = bookById(id);
      if (book != null) result.add(book);
    }
    return result;
  }

  Shelf? createShelf(String rawName) {
    final name = rawName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) return null;
    if (_shelves.any((shelf) => shelf.name == name)) return null;
    final shelf = Shelf(id: 'shelf-user-${_shelfCounter++}', name: name);
    _shelves.add(shelf);
    notifyListeners();
    return shelf;
  }

  bool addToShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null || bookById(bookId) == null) return false;
    if (shelf.bookIds.contains(bookId)) return false;
    shelf.bookIds.add(bookId);
    notifyListeners();
    return true;
  }

  bool removeFromShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return false;
    final removed = shelf.bookIds.remove(bookId);
    if (removed) notifyListeners();
    return removed;
  }

  void deleteShelf(String shelfId) {
    final before = _shelves.length;
    _shelves.removeWhere((shelf) => shelf.id == shelfId);
    if (_shelves.length != before) notifyListeners();
  }

  bool isBookDownloaded(String bookId) => _downloadedBooks.contains(bookId);

  bool toggleBookDownload(String bookId) {
    if (bookById(bookId) == null) return false;
    final added = _downloadedBooks.add(bookId);
    if (!added) _downloadedBooks.remove(bookId);
    notifyListeners();
    return added;
  }

  bool isAudioDownloaded(String trackId) => _downloadedAudio.contains(trackId);

  bool toggleAudioDownload(String trackId) {
    if (trackById(trackId) == null) return false;
    final added = _downloadedAudio.add(trackId);
    if (!added) _downloadedAudio.remove(trackId);
    notifyListeners();
    return added;
  }

  // ---------------------------------------------------------------------------
  // User-added books
  // ---------------------------------------------------------------------------

  Book addUserBook({
    required String title,
    required String author,
    required String category,
    required String text,
    required List<Color> coverColors,
  }) {
    final pages = paginateText(text);
    final cleanTitle = title.trim();
    final cleanAuthor = author.trim();
    final book = Book(
      id: 'user-${_userBookCounter++}',
      title: cleanTitle,
      author: cleanAuthor.isEmpty ? 'مؤلّف مجهول' : cleanAuthor,
      category: category,
      description:
          'كتاب أضافه قارئ المكتبة، محفوظ داخل مكتبتك الخاصة، ويمكنك قراءته في أي وقت.',
      coverColors: coverColors,
      pages: pages.isEmpty ? const ['لم يُضف نص لهذا الكتاب بعد.'] : pages,
      audioSeconds: 0,
      audioChapters: const [],
      year: 'إضافة شخصية',
      userAdded: true,
    );
    _books.insert(0, book);
    notifyListeners();
    return book;
  }

  static List<String> paginateText(String raw) {
    final text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
    if (text.isEmpty) return const [];
    final blocks = text
        .split(RegExp(r'\n\s*\n'))
        .map((block) => block
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty)
            .join(' '))
        .where((block) => block.isNotEmpty)
        .toList();

    final pages = <String>[];
    var buffer = '';
    void flush() {
      final page = buffer.trim();
      if (page.isNotEmpty) pages.add(page);
      buffer = '';
    }

    for (final block in blocks) {
      for (final chunk in _splitLongBlock(block, 700)) {
        if (buffer.isNotEmpty && buffer.length + chunk.length + 2 > 760) {
          flush();
        }
        buffer += (buffer.isEmpty ? '' : '\n\n') + chunk;
      }
    }
    flush();
    return pages;
  }

  static Iterable<String> _splitLongBlock(String block, int maxChars) sync* {
    if (block.length <= maxChars) {
      yield block;
      return;
    }
    final words = block.split(RegExp(r'\s+'));
    final buffer = StringBuffer();
    for (final word in words) {
      if (buffer.isNotEmpty && buffer.length + word.length + 1 > maxChars) {
        yield buffer.toString();
        buffer.clear();
      }
      if (buffer.isNotEmpty) buffer.write(' ');
      buffer.write(word);
    }
    if (buffer.isNotEmpty) yield buffer.toString();
  }

  // ---------------------------------------------------------------------------
  // Appearance and reader preferences
  // ---------------------------------------------------------------------------

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  double get readerFontSize => _readerFontSize;

  double get readerLineHeight => _readerLineHeight;

  ReaderFont get readerFont => _readerFont;

  void setReaderFontSize(double size) {
    _readerFontSize = size.clamp(16.0, 30.0).toDouble();
    notifyListeners();
  }

  void setReaderLineHeight(double height) {
    _readerLineHeight = height.clamp(1.4, 2.4).toDouble();
    notifyListeners();
  }

  void setReaderFont(ReaderFont font) {
    if (_readerFont == font) return;
    _readerFont = font;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Audio and podcasts
  // ---------------------------------------------------------------------------

  List<AudioTrack> get tracks => List.unmodifiable(_tracks);

  List<AudioTrack> get audiobookTracks =>
      _tracks.where((track) => track.kind == AudioKind.audiobook).toList();

  List<AudioTrack> get podcastTracks =>
      _tracks.where((track) => track.kind == AudioKind.podcast).toList();

  AudioTrack? trackById(String id) {
    for (final track in _tracks) {
      if (track.id == id) return track;
    }
    return null;
  }

  AudioTrack? get currentTrack => _currentTrack;

  bool get isPlaying => _isPlaying;

  Duration get audioPosition => _audioPosition;

  double get audioSpeed => _audioSpeed;

  bool isAudioCompleted(String trackId) => _completedAudio.contains(trackId);

  Duration audioTotal(AudioTrack track) =>
      Duration(seconds: track.durationSeconds);

  double audioProgress(AudioTrack track) {
    if (track.durationSeconds <= 0) return 0;
    final position = _currentTrack?.id == track.id
        ? _audioPosition
        : _audioPositions[track.id] ?? Duration.zero;
    return (position.inMilliseconds / (track.durationSeconds * 1000))
        .clamp(0.0, 1.0);
  }

  Duration audioPositionFor(AudioTrack track) {
    if (_currentTrack?.id == track.id) return _audioPosition;
    return _audioPositions[track.id] ?? Duration.zero;
  }

  void playTrack(AudioTrack track) {
    _cancelTimer();
    final total = audioTotal(track);
    if (_currentTrack?.id != track.id) {
      _currentTrack = track;
      var saved = _audioPositions[track.id] ?? Duration.zero;
      if (saved >= total) saved = Duration.zero;
      _audioPosition = saved;
    } else if (_audioPosition >= total) {
      _audioPosition = Duration.zero;
    }
    _isPlaying = true;
    _startTimer();
    notifyListeners();
  }

  void togglePlayPause() {
    final track = _currentTrack;
    if (track == null) return;
    final total = audioTotal(track);
    if (_isPlaying) {
      _isPlaying = false;
      _cancelTimer();
      _audioPositions[track.id] = _audioPosition;
    } else {
      if (_audioPosition >= total) _audioPosition = Duration.zero;
      _isPlaying = true;
      _startTimer();
    }
    notifyListeners();
  }

  void seekAudio(Duration position) {
    final track = _currentTrack;
    if (track == null) return;
    _audioPosition = _clampAudio(position, track);
    _audioPositions[track.id] = _audioPosition;
    notifyListeners();
  }

  void skipAudio(int seconds) {
    seekAudio(_audioPosition + Duration(seconds: seconds));
  }

  void setAudioSpeed(double speed) {
    _audioSpeed = speed.clamp(0.75, 2.0).toDouble();
    notifyListeners();
  }

  void stopAudio() {
    _cancelTimer();
    final track = _currentTrack;
    if (track != null) _audioPositions[track.id] = _audioPosition;
    _currentTrack = null;
    _isPlaying = false;
    notifyListeners();
  }

  int chapterIndexFor(AudioTrack track) {
    final count = track.chapters.length;
    if (count <= 1) return 0;
    final position =
        _currentTrack?.id == track.id ? _audioPosition : Duration.zero;
    final ratio = position.inMilliseconds / (track.durationSeconds * 1000);
    return (ratio * count).floor().clamp(0, count - 1);
  }

  Duration chapterStart(AudioTrack track, int index) {
    final count = track.chapters.length;
    if (count <= 0) return Duration.zero;
    return Duration(seconds: (track.durationSeconds * index / count).round());
  }

  Duration _clampAudio(Duration position, AudioTrack track) {
    final total = audioTotal(track);
    if (position < Duration.zero) return Duration.zero;
    if (position > total) return total;
    return position;
  }

  void _startTimer() {
    _cancelTimer();
    _audioTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _tickAudio(),
    );
  }

  void _tickAudio() {
    final track = _currentTrack;
    if (track == null || !_isPlaying) return;
    final totalMs = track.durationSeconds * 1000;
    var next = _audioPosition.inMilliseconds + (500 * _audioSpeed).round();
    if (next >= totalMs) {
      next = totalMs;
      _isPlaying = false;
      _cancelTimer();
      _completedAudio.add(track.id);
    }
    _audioPosition = Duration(milliseconds: next);
    _audioPositions[track.id] = _audioPosition;
    notifyListeners();
  }

  void _cancelTimer() {
    _audioTimer?.cancel();
    _audioTimer = null;
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }
}

String normalizeArabic(String input) {
  return input
      .replaceAll(RegExp(r'[\u064B-\u0652\u0640]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .toLowerCase()
      .trim();
}

String arabicDigits(Object value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((char) {
    final code = char.codeUnitAt(0);
    if (code >= 48 && code <= 57) return digits[code - 48];
    return char;
  }).join();
}

String formatDuration(Duration duration) {
  final totalSeconds = duration.inSeconds.clamp(0, 359999);
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) return arabicDigits('$hours:$mm:$ss');
  return arabicDigits('$mm:$ss');
}
