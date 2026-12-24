import 'dart:async';

import 'package:flutter/material.dart';

import '../data/audio_data.dart';
import '../data/catalog.dart';
import '../models.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _seedDemoState();
  }

  final List<Book> _books = [];

  final Set<String> _favorites = {};
  final List<Shelf> _shelves = [];
  final Map<String, double> _progress = {};
  final Set<String> _completed = {};
  final Map<String, DateTime> _completedAt = {};
  final Set<String> _downloadedBooks = {};
  final Set<String> _downloadedAudios = {};
  final Map<String, int> _audioProgress = {};
  String? _lastReadBookId;

  double _readerFontSize = 20;
  double _readerLineHeight = 2.0;
  ReaderFont _readerFont = ReaderFont.system;
  ReaderTheme _readerTheme = ReaderTheme.midnight;
  ThemeMode _themeMode = ThemeMode.dark;
  BookCategory? _libraryCategory;

  AudioTrack? _currentTrack;
  bool _isPlaying = false;
  double _position = 0;
  double _speed = 1.0;
  Timer? _audioTimer;
  bool _audioJustCompleted = false;
  bool _disposed = false;

  void _seedDemoState() {
    _books.addAll(builtInBooks);
    _favorites.addAll({'alf-layla', 'tawq'});
    _shelves.add(
      Shelf(
        id: 'shelf-next',
        name: 'قائمتي القادمة',
        emoji: '📚',
        paletteIndex: 3,
        bookIds: ['hayy', 'rifla-battuta'],
      ),
    );
    _progress['kalila'] = 0.34;
    _progress['muqaddimah'] = 0.72;
    _lastReadBookId = 'kalila';
    _downloadedBooks.addAll({'kalila', 'tawq'});
    _downloadedAudios.add('aud-kalila');
    _audioProgress['aud-layla'] = 1060;
    _audioProgress['pod-1'] = 300;
  }

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _audioTimer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------- Library

  List<Book> get books => List.unmodifiable(_books);

  Book? bookById(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  int get totalBooks => _books.length;
  int get totalAudioBooks => audiobooks.length;
  int get totalPodcasts => podcasts.length;
  int get importedCount => _books.where((b) => b.isImported).length;

  int categoryCount(BookCategory category) =>
      _books.where((b) => b.category == category).length;

  BookCategory? get libraryCategory => _libraryCategory;

  void setLibraryCategory(BookCategory? category) {
    _libraryCategory = category;
    _emit();
  }

  // ------------------------------------------------------------- Favourites

  bool isFavorite(String id) => _favorites.contains(id);
  int get favoritesCount => _favorites.length;

  List<Book> get favoriteBooks =>
      _books.where((b) => _favorites.contains(b.id)).toList();

  void toggleFavorite(String id) {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    _emit();
  }

  // ----------------------------------------------------------------- Shelves

  List<Shelf> get shelves => List.unmodifiable(_shelves);

  Shelf? shelfById(String id) {
    for (final shelf in _shelves) {
      if (shelf.id == id) return shelf;
    }
    return null;
  }

  List<Book> booksForShelf(String shelfId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return const [];
    return [
      for (final bookId in shelf.bookIds)
        if (bookById(bookId) != null) bookById(bookId)!,
    ];
  }

  bool isInShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    return shelf?.bookIds.contains(bookId) ?? false;
  }

  Shelf createShelf({
    required String name,
    required String emoji,
    required int paletteIndex,
  }) {
    final shelf = Shelf(
      id: 'shelf-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'رفّي' : name.trim(),
      emoji: emoji,
      paletteIndex: paletteIndex,
    );
    _shelves.add(shelf);
    _emit();
    return shelf;
  }

  void deleteShelf(String shelfId) {
    _shelves.removeWhere((s) => s.id == shelfId);
    _emit();
  }

  bool addToShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null || shelf.bookIds.contains(bookId)) return false;
    shelf.bookIds.add(bookId);
    _emit();
    return true;
  }

  void removeFromShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return;
    shelf.bookIds.remove(bookId);
    _emit();
  }

  // ----------------------------------------------------- Reading and progress

  double progressFor(String id) {
    if (_completed.contains(id)) return 1.0;
    return rawProgress(id);
  }

  double rawProgress(String id) {
    final value = _progress[id] ?? 0.0;
    return value.clamp(0.0, 1.0).toDouble();
  }

  bool isCompleted(String id) => _completed.contains(id);
  int get completedCount => _completed.length;

  DateTime? completedAtFor(String id) => _completedAt[id];

  List<Book> get completedBooks {
    final list = _books.where((b) => _completed.contains(b.id)).toList();
    list.sort((a, b) {
      final da = _completedAt[a.id] ?? DateTime.fromMillisecondsSinceEpoch(0);
      final db = _completedAt[b.id] ?? DateTime.fromMillisecondsSinceEpoch(0);
      return db.compareTo(da);
    });
    return list;
  }

  String? get lastReadBookId => _lastReadBookId;

  Book? get lastReadBook {
    final id = _lastReadBookId;
    if (id == null) return null;
    return bookById(id);
  }

  void openBook(String id) {
    _lastReadBookId = id;
  }

  void setReadingPosition(String id, double fraction) {
    final value = fraction.clamp(0.0, 1.0).toDouble();
    _lastReadBookId = id;
    if (_completed.contains(id)) return;
    _progress[id] = value;
  }

  bool completeBook(String id) {
    if (_completed.contains(id)) return false;
    _completed.add(id);
    _completedAt[id] = DateTime.now();
    _progress[id] = 1.0;
    _lastReadBookId = id;
    _emit();
    return true;
  }

  void commitReadingProgress() {
    _emit();
  }

  // ------------------------------------------------------------- Downloads

  bool isDownloaded(String bookId) => _downloadedBooks.contains(bookId);
  int get downloadedBooksCount => _downloadedBooks.length;

  List<Book> get downloadedBooks =>
      _books.where((b) => _downloadedBooks.contains(b.id)).toList();

  void toggleBookDownload(String bookId) {
    if (_downloadedBooks.contains(bookId)) {
      _downloadedBooks.remove(bookId);
    } else {
      _downloadedBooks.add(bookId);
    }
    _emit();
  }

  bool isAudioDownloaded(String trackId) => _downloadedAudios.contains(trackId);
  int get downloadedAudiosCount => _downloadedAudios.length;

  List<AudioTrack> get downloadedAudioTracks => allAudioTracks
      .where((track) => _downloadedAudios.contains(track.id))
      .toList();

  void toggleAudioDownload(String trackId) {
    if (_downloadedAudios.contains(trackId)) {
      _downloadedAudios.remove(trackId);
    } else {
      _downloadedAudios.add(trackId);
    }
    _emit();
  }

  // --------------------------------------------------------- Imported books

  void addImportedBook(Book book) {
    _books.add(book);
    _emit();
  }

  void removeImportedBook(String id) {
    final book = bookById(id);
    if (book == null || !book.isImported) return;
    _books.removeWhere((b) => b.id == id);
    _favorites.remove(id);
    _downloadedBooks.remove(id);
    _progress.remove(id);
    _completed.remove(id);
    _completedAt.remove(id);
    for (final shelf in _shelves) {
      shelf.bookIds.remove(id);
    }
    if (_lastReadBookId == id) {
      _lastReadBookId = null;
      for (final entry in _progress.entries) {
        if (bookById(entry.key) != null) {
          _lastReadBookId = entry.key;
          break;
        }
      }
    }
    _emit();
  }

  // --------------------------------------------------------- Reader settings

  double get readerFontSize => _readerFontSize;
  double get readerLineHeight => _readerLineHeight;
  ReaderFont get readerFont => _readerFont;
  ReaderTheme get readerTheme => _readerTheme;

  void setReaderFontSize(double value) {
    _readerFontSize = value.clamp(16.0, 34.0).toDouble();
    _emit();
  }

  void setReaderLineHeight(double value) {
    _readerLineHeight = value.clamp(1.6, 2.6).toDouble();
    _emit();
  }

  void setReaderFont(ReaderFont font) {
    _readerFont = font;
    _emit();
  }

  void setReaderTheme(ReaderTheme theme) {
    _readerTheme = theme;
    _emit();
  }

  void resetReaderSettings() {
    _readerFontSize = 20;
    _readerLineHeight = 2.0;
    _readerFont = ReaderFont.system;
    _readerTheme = ReaderTheme.midnight;
    _emit();
  }

  // ------------------------------------------------------------------- Theme

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _emit();
  }

  // ------------------------------------------------------------ Audio player

  AudioTrack? get currentTrack => _currentTrack;
  bool get isPlaying => _isPlaying;
  double get playbackSpeed => _speed;
  bool get audioJustCompleted => _audioJustCompleted;

  int get positionSeconds {
    final track = _currentTrack;
    if (track == null) return 0;
    return _position.floor().clamp(0, track.durationSeconds).toInt();
  }

  double audioFraction(AudioTrack track) {
    if (track.durationSeconds <= 0) return 0;
    if (_currentTrack?.id == track.id) {
      return (_position / track.durationSeconds).clamp(0.0, 1.0).toDouble();
    }
    final saved = _audioProgress[track.id] ?? 0;
    return (saved / track.durationSeconds).clamp(0.0, 1.0).toDouble();
  }

  bool isAudioFinished(AudioTrack track) {
    if (track.durationSeconds <= 0) return false;
    if (_currentTrack?.id == track.id) {
      return _position >= track.durationSeconds - 1;
    }
    final saved = _audioProgress[track.id] ?? 0;
    return saved >= track.durationSeconds - 1;
  }

  void openAudioTrack(AudioTrack track) {
    if (_currentTrack?.id == track.id) {
      if (!_isPlaying) toggleAudioPlay();
      return;
    }
    _startTrack(track);
  }

  void _startTrack(AudioTrack track) {
    _audioTimer?.cancel();
    _currentTrack = track;
    final saved = _audioProgress[track.id] ?? 0;
    if (saved >= track.durationSeconds - 1) {
      _position = 0;
    } else {
      _position =
          saved.toDouble().clamp(0.0, track.durationSeconds.toDouble()).toDouble();
    }
    _isPlaying = true;
    _audioJustCompleted = false;
    _startTimer();
    _emit();
  }

  void _startTimer() {
    _audioTimer?.cancel();
    _audioTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _onAudioTick();
    });
  }

  void _onAudioTick() {
    final track = _currentTrack;
    if (track == null || !_isPlaying) return;
    final next = _position + _speed;
    if (next >= track.durationSeconds) {
      _position = track.durationSeconds.toDouble();
      _isPlaying = false;
      _audioTimer?.cancel();
      _audioProgress[track.id] = track.durationSeconds;
      final bookId = track.bookId;
      if (bookId != null && !_completed.contains(bookId)) {
        _completed.add(bookId);
        _completedAt[bookId] = DateTime.now();
        _progress[bookId] = 1.0;
      }
      _audioJustCompleted = true;
    } else {
      _position = next;
      _audioProgress[track.id] = _position.floor();
    }
    _emit();
  }

  void toggleAudioPlay() {
    final track = _currentTrack;
    if (track == null) return;
    if (_isPlaying) {
      _isPlaying = false;
      _audioTimer?.cancel();
      _audioProgress[track.id] = _position.floor();
    } else {
      if (_position >= track.durationSeconds - 1) {
        _position = 0;
      }
      _isPlaying = true;
      _audioJustCompleted = false;
      _startTimer();
    }
    _emit();
  }

  void seekAudio(int seconds) {
    final track = _currentTrack;
    if (track == null) return;
    final value = seconds.clamp(0, track.durationSeconds).toInt();
    _position = value.toDouble();
    _audioProgress[track.id] = value;
    if (value >= track.durationSeconds) {
      _isPlaying = false;
      _audioTimer?.cancel();
    }
    _emit();
  }

  void skipAudio(int deltaSeconds) {
    seekAudio(positionSeconds + deltaSeconds);
  }

  void cycleAudioSpeed() {
    const speeds = [1.0, 1.25, 1.5, 1.75, 2.0];
    final index = speeds.indexOf(_speed);
    _speed = speeds[(index + 1) % speeds.length];
    _emit();
  }

  void stopAudio() {
    _audioTimer?.cancel();
    final track = _currentTrack;
    if (track != null) {
      final value = _position.floor().clamp(0, track.durationSeconds).toInt();
      if (value < track.durationSeconds) {
        _audioProgress[track.id] = value;
      }
    }
    _currentTrack = null;
    _isPlaying = false;
    _position = 0;
    _audioJustCompleted = false;
    _emit();
  }

  void clearAudioJustCompleted() {
    _audioJustCompleted = false;
  }

  // ------------------------------------------------------------------- Reset

  void resetLibraryData() {
    _audioTimer?.cancel();
    _currentTrack = null;
    _isPlaying = false;
    _position = 0;
    _speed = 1.0;
    _audioJustCompleted = false;
    _audioProgress.clear();
    _books
      ..clear()
      ..addAll(builtInBooks);
    _favorites.clear();
    _shelves.clear();
    _progress.clear();
    _completed.clear();
    _completedAt.clear();
    _downloadedBooks.clear();
    _downloadedAudios.clear();
    _lastReadBookId = null;
    _libraryCategory = null;
    _themeMode = ThemeMode.dark;
    _readerFontSize = 20;
    _readerLineHeight = 2.0;
    _readerFont = ReaderFont.system;
    _readerTheme = ReaderTheme.midnight;
    _emit();
  }
}
