import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models.dart';

class AudioController extends ChangeNotifier {
  Timer? _timer;
  Book? _book;
  int _episodeIndex = 0;
  double _position = 0;
  bool _isPlaying = false;
  double _speed = 1;

  Book? get book => _book;
  int get episodeIndex => _episodeIndex;
  double get position => _position;
  bool get isPlaying => _isPlaying;
  double get speed => _speed;

  bool get hasBook => _book != null;

  BookChapter? get currentEpisode {
    final current = _book;
    if (current == null || current.chapters.isEmpty) return null;
    return current.chapters[
      _episodeIndex.clamp(0, current.chapters.length - 1).toInt()
    ];
  }

  double get currentDuration =>
      (currentEpisode?.seconds ?? 0).toDouble().clamp(1.0, double.infinity).toDouble();

  double get overallElapsed {
    final current = _book;
    if (current == null) return 0;
    var elapsed = _position;
    for (var i = 0; i < _episodeIndex && i < current.chapters.length; i++) {
      elapsed += current.chapters[i].seconds;
    }
    return elapsed;
  }

  double get overallPercent {
    final current = _book;
    if (current == null || current.listenSeconds <= 0) return 0;
    return (overallElapsed / current.listenSeconds).clamp(0.0, 1.0).toDouble();
  }

  bool get hasNext =>
      _book != null && _episodeIndex < (_book!.chapters.length - 1);

  bool get hasPrevious => _book != null && _episodeIndex > 0;

  void playBook(Book book, {int? episodeIndex}) {
    if (book.chapters.isEmpty) return;
    if (_book?.id != book.id) {
      _book = book;
      _episodeIndex = (episodeIndex ?? 0).clamp(0, book.chapters.length - 1).toInt();
      _position = 0;
    } else if (episodeIndex != null && episodeIndex != _episodeIndex) {
      _episodeIndex = episodeIndex.clamp(0, book.chapters.length - 1).toInt();
      _position = 0;
    }
    if (!_isPlaying && _position >= currentDuration) {
      _position = 0;
    }
    _isPlaying = true;
    _ensureTimer();
    notifyListeners();
  }

  void togglePlay() {
    final current = _book;
    if (current == null) return;
    if (_isPlaying) {
      _isPlaying = false;
      _timer?.cancel();
      _timer = null;
    } else {
      if (_position >= currentDuration) _position = 0;
      _isPlaying = true;
      _ensureTimer();
    }
    notifyListeners();
  }

  void setSpeed(double value) {
    if (_speed == value) return;
    _speed = value;
    notifyListeners();
  }

  void seekToFraction(double fraction) {
    if (_book == null) return;
    _position = (fraction.clamp(0.0, 1.0) * currentDuration)
        .clamp(0.0, currentDuration)
        .toDouble();
    notifyListeners();
  }

  void seekRelative(int seconds) {
    final current = _book;
    if (current == null) return;
    final target = _position + seconds;
    if (target < 0) {
      _position = 0;
    } else if (target >= currentDuration) {
      if (hasNext) {
        _episodeIndex++;
        _position = 0;
      } else {
        _position = currentDuration;
        _isPlaying = false;
        _cancelTimer();
      }
    } else {
      _position = target;
    }
    notifyListeners();
  }

  void playEpisode(int index) {
    final current = _book;
    if (current == null) return;
    if (index < 0 || index >= current.chapters.length) return;
    _episodeIndex = index;
    _position = 0;
    _isPlaying = true;
    _ensureTimer();
    notifyListeners();
  }

  void nextEpisode() {
    if (hasNext) playEpisode(_episodeIndex + 1);
  }

  void previousEpisode() {
    if (_position > 3 || !hasPrevious) {
      _position = 0;
      notifyListeners();
    } else {
      playEpisode(_episodeIndex - 1);
    }
  }

  void dismiss() {
    _cancelTimer();
    _book = null;
    _episodeIndex = 0;
    _position = 0;
    _isPlaying = false;
    notifyListeners();
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick(Timer timer) {
    final current = _book;
    if (current == null || !_isPlaying) return;
    _position += _speed;
    while (_episodeIndex < current.chapters.length - 1 &&
        _position >= currentDuration) {
      _position -= currentDuration;
      _episodeIndex++;
    }
    if (_position >= currentDuration) {
      _position = currentDuration;
      _isPlaying = false;
      _cancelTimer();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }
}
