import 'package:flutter/material.dart';

enum BookCategory {
  novel('روايات أدبية', '📖'),
  detective('روايات بوليسية', '🕵️'),
  fantasy('روايات خيالية', '✨'),
  sad('روايات حزينة', '🥀'),
  shortStories('قصص قصيرة', '📚'),
  poetry('شعر', '✒️'),
  heritage('أدب وتراث', '🏛️'),
  philosophy('فلسفة', '🧠'),
  history('تاريخ ورحلات', '🗺️'),
  psychology('علم النفس', '💭'),
  economics('اقتصاد', '📈'),
  culture('ثقافة ومقالات', '📰'),
  sudanese('أدب سوداني', '🌍');

  const BookCategory(this.label, this.emoji);

  final String label;
  final String emoji;
}

class BookChapter {
  BookChapter(this.title, this.body);

  final String title;
  final String body;
}

class Book {
  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.chapters,
    required this.paletteIndex,
    required this.emoji,
    this.isClassic = false,
    this.source = 'ملكية عامة',
    this.audioId,
    this.isImported = false,
    this.importedFormat,
    this.importedBytes,
    this.addedAt,
  });

  final String id;
  final String title;
  final String author;
  final BookCategory category;
  final String description;
  final List<BookChapter> chapters;
  final int paletteIndex;
  final String emoji;
  final bool isClassic;
  final String source;
  final String? audioId;
  final bool isImported;
  final String? importedFormat;
  final int? importedBytes;
  final DateTime? addedAt;

  late final String fullText = chapters
      .map((c) => '${c.title}\n${c.body}')
      .join('\n\n');

  late final int wordCount = () {
    var count = 0;
    for (final chapter in chapters) {
      count += RegExp(r'\S+').allMatches(chapter.body).length;
    }
    return count;
  }();

  int get estimatedMinutes {
    final minutes = (wordCount / 170).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  bool get hasAudio => audioId != null;

  bool get isPdf => importedFormat == 'pdf';
  bool get isEpub => importedFormat == 'epub';
  bool get isTxt => importedFormat == 'txt';
}

class AudioChapter {
  AudioChapter(this.title, this.startSeconds);

  final String title;
  final int startSeconds;
}

class AudioTrack {
  AudioTrack({
    required this.id,
    required this.title,
    required this.author,
    required this.narrator,
    required this.description,
    required this.durationSeconds,
    required this.paletteIndex,
    required this.emoji,
    required this.chapters,
    this.bookId,
    this.isPodcast = false,
    this.showName,
  });

  final String id;
  final String title;
  final String author;
  final String narrator;
  final String description;
  final int durationSeconds;
  final int paletteIndex;
  final String emoji;
  final List<AudioChapter> chapters;
  final String? bookId;
  final bool isPodcast;
  final String? showName;

  String get byline => isPodcast
      ? '${showName ?? author} • تقديم: $narrator'
      : '$author • بصوت: $narrator';

  String get shortByline => isPodcast ? (showName ?? author) : author;
}

class Shelf {
  Shelf({
    required this.id,
    required this.name,
    required this.emoji,
    required this.paletteIndex,
    List<String>? bookIds,
  }) : bookIds = bookIds ?? <String>[];

  final String id;
  String name;
  final String emoji;
  final int paletteIndex;
  final List<String> bookIds;
}

enum ReaderFont {
  system('افتراضي', null),
  serif('نسخي', 'serif'),
  mono('أحادي', 'monospace');

  const ReaderFont(this.label, this.family);

  final String label;
  final String? family;
}

enum ReaderTheme {
  midnight(
    'أسود',
    Color(0xFF000000),
    Color(0xFFF3ECDD),
    Color(0xFFA89C86),
    Color(0xFFD9B56A),
  ),
  charcoal(
    'فحمي',
    Color(0xFF15151A),
    Color(0xFFEDE7DC),
    Color(0xFFA9A296),
    Color(0xFFE0B96B),
  ),
  paper(
    'ورقي',
    Color(0xFFF7EFDF),
    Color(0xFF2C251C),
    Color(0xFF7B6D5A),
    Color(0xFF8A6421),
  );

  const ReaderTheme(
    this.label,
    this.background,
    this.textColor,
    this.mutedColor,
    this.accentColor,
  );

  final String label;
  final Color background;
  final Color textColor;
  final Color mutedColor;
  final Color accentColor;
}

class ExtractedContent {
  ExtractedContent({required this.title, required this.author, required this.text});

  final String title;
  final String author;
  final String text;
}
