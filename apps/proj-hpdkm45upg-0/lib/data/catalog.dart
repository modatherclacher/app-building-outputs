import '../format.dart';
import '../models.dart';
import 'audio_data.dart';
import 'classical_books.dart';
import 'original_books.dart';

final List<Book> builtInBooks = [...classicalBooks, ...originalBooks];

List<Book> booksInCategory(List<Book> books, BookCategory category) =>
    books.where((book) => book.category == category).toList();

List<Book> searchBooks(
  List<Book> books,
  String query, {
  bool inText = false,
}) {
  final terms = query
      .trim()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .map(normalizeArabic)
      .toList();
  if (terms.isEmpty) return const [];

  final result = <Book>[];
  for (final book in books) {
    final haystack = StringBuffer()
      ..write(normalizeArabic(book.title))
      ..write(' ')
      ..write(normalizeArabic(book.author))
      ..write(' ')
      ..write(normalizeArabic(book.category.label))
      ..write(' ')
      ..write(normalizeArabic(book.source));
    if (inText) {
      haystack
        ..write(' ')
        ..write(normalizeArabic(book.description));
      for (final chapter in book.chapters) {
        haystack
          ..write(' ')
          ..write(normalizeArabic(chapter.title))
          ..write(' ')
          ..write(normalizeArabic(chapter.body));
      }
    }
    final hay = haystack.toString();
    if (terms.every(hay.contains)) {
      result.add(book);
    }
  }
  return result;
}

AudioTrack? bookAudioTrack(Book book) => audioTrackById(book.audioId);
