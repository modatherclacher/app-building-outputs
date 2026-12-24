import 'package:flutter/material.dart';

enum AudioKind { audiobook, podcast }

enum ReaderFont { naskh, sans }

extension ReaderFontStyle on ReaderFont {
  String get label => switch (this) {
        ReaderFont.naskh => 'نسخ',
        ReaderFont.sans => 'حديث',
      };

  String? get family => switch (this) {
        ReaderFont.naskh => 'serif',
        ReaderFont.sans => 'sans-serif',
      };
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.coverColors,
    required this.pages,
    required this.audioSeconds,
    required this.audioChapters,
    required this.year,
    this.userAdded = false,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final List<Color> coverColors;
  final List<String> pages;
  final int audioSeconds;
  final List<String> audioChapters;
  final String year;
  final bool userAdded;

  int get pageCount => pages.length;

  bool get hasAudio => audioSeconds > 0;
}

class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.durationSeconds,
    required this.coverColors,
    required this.kind,
    required this.chapters,
    this.bookId,
  });

  final String id;
  final String title;
  final String author;
  final String description;
  final int durationSeconds;
  final List<Color> coverColors;
  final AudioKind kind;
  final List<String> chapters;
  final String? bookId;

  bool get isPodcast => kind == AudioKind.podcast;
}

class Shelf {
  Shelf({
    required this.id,
    required this.name,
    List<String>? bookIds,
  }) : bookIds = bookIds ?? <String>[];

  final String id;
  String name;
  final List<String> bookIds;
}

class ReadingProgress {
  ReadingProgress({
    required this.bookId,
    this.pageIndex = 0,
    this.completed = false,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  final String bookId;
  int pageIndex;
  bool completed;
  DateTime updatedAt;
}
