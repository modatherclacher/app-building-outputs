import 'package:flutter/material.dart';

enum LibraryCategory {
  novels('روايات', '📖'),
  stories('قصص قصيرة', '🌙'),
  poetry('شعر', '🪶'),
  literature('أدب', '📜'),
  philosophy('فلسفة', '🏛️'),
  history('تاريخ', '🧭'),
  psychology('علم النفس', '🌌'),
  economics('اقتصاد', '⚖️'),
  culture('ثقافة', '🎭'),
  audiobooks('كتب صوتية', '🎧'),
  podcasts('بودكاست', '🎙️');

  const LibraryCategory(this.label, this.emoji);
  final String label;
  final String emoji;
}

enum BookKind { text, audio, podcast }

class BookChapter {
  const BookChapter({required this.title, this.body = '', this.seconds = 0});

  final String title;
  final String body;
  final int seconds;
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.kind,
    required this.description,
    required this.coverStyle,
    required this.glyph,
    required this.rating,
    required this.year,
    required this.chapters,
    this.tags = const [],
    this.narrator,
    this.imported = false,
    this.formatLabel,
    this.createdOrder = 0,
  });

  final String id;
  final String title;
  final String author;
  final LibraryCategory category;
  final BookKind kind;
  final String description;
  final int coverStyle;
  final String glyph;
  final double rating;
  final String year;
  final List<BookChapter> chapters;
  final List<String> tags;
  final String? narrator;
  final bool imported;
  final String? formatLabel;
  final int createdOrder;

  bool get hasText => kind == BookKind.text;
  bool get isAudio => kind != BookKind.text;

  String get kindLabel {
    switch (kind) {
      case BookKind.text:
        return 'كتاب';
      case BookKind.audio:
        return 'كتاب صوتي';
      case BookKind.podcast:
        return 'بودكاست';
    }
  }

  int get listenSeconds =>
      chapters.fold<int>(0, (total, chapter) => total + chapter.seconds);

  int get wordCount => chapters.fold<int>(0, (total, chapter) {
    final words = chapter.body
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .length;
    return total + words;
  });

  int get readingMinutes {
    final minutes = (wordCount / 170).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  String get searchIndex =>
      '$title $author ${category.label} ${tags.join(' ')} $description ${kindLabel}'
          .toLowerCase();

  Book copyWith({
    String? id,
    String? title,
    String? author,
    LibraryCategory? category,
    String? description,
    List<BookChapter>? chapters,
    List<String>? tags,
    int? coverStyle,
    String? glyph,
    int? createdOrder,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      kind: kind,
      description: description ?? this.description,
      coverStyle: coverStyle ?? this.coverStyle,
      glyph: glyph ?? this.glyph,
      rating: rating,
      year: year,
      chapters: chapters ?? this.chapters,
      tags: tags ?? this.tags,
      narrator: narrator,
      imported: imported,
      formatLabel: formatLabel,
      createdOrder: createdOrder ?? this.createdOrder,
    );
  }
}

class Shelf {
  Shelf({
    required this.id,
    required this.name,
    required this.emoji,
    List<String>? bookIds,
  }) : bookIds = bookIds ?? <String>[];

  final String id;
  String name;
  String emoji;
  final List<String> bookIds;
}

class ReadingProgress {
  const ReadingProgress({
    required this.percent,
    required this.scrollOffset,
    required this.updatedAt,
  });

  final double percent;
  final double scrollOffset;
  final DateTime updatedAt;

  ReadingProgress copyWith({
    double? percent,
    double? scrollOffset,
    DateTime? updatedAt,
  }) {
    return ReadingProgress(
      percent: percent ?? this.percent,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum ReaderFont {
  system('النظام', []),
  naskh('نسخي', ['Noto Naskh Arabic', 'Amiri', 'Geeza Pro', 'serif']),
  kufi('كوفي', ['Noto Kufi Arabic', 'Cairo', 'Tahoma', 'sans-serif']);

  const ReaderFont(this.label, this.fallback);
  final String label;
  final List<String> fallback;
}

enum ReaderTheme {
  night('ليلي', Color(0xFF0C0B0A), Color(0xFFEAE1D0), Color(0xFFB9AE9A)),
  warm('دافئ', Color(0xFFF4EBDD), Color(0xFF2A2117), Color(0xFF6B5B47)),
  ink('أسود', Color(0xFF000000), Color(0xFFF5F5F5), Color(0xFFB8B8B8));

  const ReaderTheme(this.label, this.background, this.foreground, this.muted);
  final String label;
  final Color background;
  final Color foreground;
  final Color muted;
}

class ReaderSettings {
  const ReaderSettings({
    this.fontSize = 20,
    this.lineHeight = 1.9,
    this.font = ReaderFont.system,
    this.theme = ReaderTheme.night,
    this.justify = true,
  });

  final double fontSize;
  final double lineHeight;
  final ReaderFont font;
  final ReaderTheme theme;
  final bool justify;

  ReaderSettings copyWith({
    double? fontSize,
    double? lineHeight,
    ReaderFont? font,
    ReaderTheme? theme,
    bool? justify,
  }) {
    return ReaderSettings(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      font: font ?? this.font,
      theme: theme ?? this.theme,
      justify: justify ?? this.justify,
    );
  }
}
