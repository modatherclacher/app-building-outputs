import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:xml/xml.dart';

import '../models.dart';

class ImportException implements Exception {
  ImportException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ImportJob {
  ImportJob({required this.bytes, required this.extension});

  final Uint8List bytes;
  final String extension;
}

String extensionOf(String fileName) {
  final lower = fileName.toLowerCase();
  if (lower.endsWith('.pdf')) return 'pdf';
  if (lower.endsWith('.epub')) return 'epub';
  if (lower.endsWith('.txt')) return 'txt';
  return '';
}

String fileNameWithoutExtension(String fileName) {
  final name = fileName.split('/').last.split('\\').last;
  final dot = name.lastIndexOf('.');
  if (dot <= 0) return name;
  return name.substring(0, dot);
}

ExtractedContent extractBookContent(ImportJob job) {
  switch (job.extension) {
    case 'pdf':
      return _extractPdf(job.bytes);
    case 'epub':
      return _extractEpub(job.bytes);
    case 'txt':
      return _extractTxt(job.bytes);
    default:
      throw ImportException(
        'صيغة الملف غير مدعومة. اختر ملفًا بصيغة PDF أو EPUB أو TXT.',
      );
  }
}

ExtractedContent _extractTxt(Uint8List bytes) {
  var decoded = utf8.decode(bytes, allowMalformed: true);
  final broken = '�'.allMatches(decoded).length;
  if (decoded.isNotEmpty && broken / decoded.length > 0.03) {
    final fallback = latin1.decode(bytes);
    if (fallback.trim().isNotEmpty) decoded = fallback;
  }
  if (decoded.isNotEmpty && decoded.codeUnitAt(0) == 0xFEFF) {
    decoded = decoded.substring(1);
  }
  final text = _cleanText(decoded);
  if (text.length < 8) {
    throw ImportException('الملف النصي فارغ أو لا يحتوي نصًا كافيًا.');
  }
  return ExtractedContent(title: '', author: '', text: text);
}

ExtractedContent _extractPdf(Uint8List bytes) {
  PdfDocument? document;
  try {
    document = PdfDocument(inputBytes: bytes);
    final extracted = PdfTextExtractor(document).extractText();
    final text = _cleanText(extracted);
    if (text.length < 24) {
      throw ImportException(
        'لم نعثر على نصٍّ داخل هذا الملف. قد يكون ملف PDF صورًا ممسوحة ضوئيًا، أو نصه غير قابل للاستخراج.',
      );
    }
    return ExtractedContent(title: '', author: '', text: text);
  } on ImportException {
    rethrow;
  } catch (error) {
    final message = error.toString().toLowerCase();
    if (message.contains('password') ||
        message.contains('encrypt') ||
        message.contains('protected') ||
        message.contains('security')) {
      throw ImportException(
        'هذا الملف محمي بكلمة مرور، ولا يمكن استخراج نصه. أزل الحماية ثم أعد المحاولة.',
      );
    }
    throw ImportException(
      'تعذر فتح ملف PDF. تأكد من أن الملف سليم وأنه بصيغة PDF صحيحة.',
    );
  } finally {
    document?.dispose();
  }
}

ExtractedContent _extractEpub(Uint8List bytes) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw ImportException('تعذر فتح ملف EPUB. تأكد من أن الملف سليم.');
  }

  final entries = <String, ArchiveFile>{};
  for (final file in archive.files) {
    if (file.isFile) {
      entries[_normalizePath(file.name)] = file;
    }
  }
  if (entries.isEmpty) {
    throw ImportException('ملف EPUB فارغ أو تالف.');
  }

  String? title;
  String? author;
  final orderedPaths = <String>[];

  String? opfPath;
  final container = _readEntry(entries, 'META-INF/container.xml');
  if (container != null) {
    try {
      final xml = XmlDocument.parse(container);
      for (final element in xml.findAllElements('rootfile')) {
        final path = element.getAttribute('full-path');
        if (path != null && path.isNotEmpty) {
          opfPath = _normalizePath(path);
          break;
        }
      }
    } catch (_) {
      opfPath = null;
    }
  }
  opfPath ??= _findFirst(entries, (path) => path.endsWith('.opf'));

  final opfContent = opfPath == null ? null : _readEntry(entries, opfPath);
  if (opfContent != null) {
    try {
      final opf = XmlDocument.parse(opfContent);
      title = _firstText(opf, 'dc:title');
      author = _firstText(opf, 'dc:creator');
      final manifest = <String, String>{};
      for (final item in opf.findAllElements('item')) {
        final id = item.getAttribute('id');
        final href = item.getAttribute('href');
        if (id != null && href != null) manifest[id] = href;
      }
      final opfDir = _directoryOf(opfPath!);
      for (final itemref in opf.findAllElements('itemref')) {
        final idref = itemref.getAttribute('idref');
        final href = idref == null ? null : manifest[idref];
        if (href == null) continue;
        final resolved = _resolveHref(opfDir, href);
        if (entries.containsKey(resolved) && !orderedPaths.contains(resolved)) {
          orderedPaths.add(resolved);
        }
      }
    } catch (_) {
      // Fall back to scanning every HTML document in the archive.
    }
  }

  if (orderedPaths.isEmpty) {
    final candidates = entries.keys
        .where((path) {
          final lower = path.toLowerCase();
          return lower.endsWith('.xhtml') ||
              lower.endsWith('.html') ||
              lower.endsWith('.htm');
        })
        .toList()
      ..sort();
    orderedPaths.addAll(candidates);
  }

  final sections = <String>[];
  for (final path in orderedPaths) {
    final raw = _readEntry(entries, path);
    if (raw == null) continue;
    final text = _htmlToText(raw);
    if (text.trim().isNotEmpty) sections.add(text.trim());
  }

  final fullText = _cleanText(sections.join('\n\n'));
  if (fullText.length < 24) {
    throw ImportException(
      'لم نعثر على نصٍّ داخل ملف EPUB. تأكد من أن الكتاب يحتوي فصولًا نصية.',
    );
  }
  return ExtractedContent(title: title ?? '', author: author ?? '', text: fullText);
}

String? _firstText(XmlDocument document, String tag) {
  for (final element in document.findAllElements(tag)) {
    final value = element.innerText.trim();
    if (value.isNotEmpty) return value;
  }
  return null;
}

String? _findFirst(
  Map<String, ArchiveFile> entries,
  bool Function(String path) test,
) {
  for (final path in entries.keys) {
    if (test(path)) return path;
  }
  return null;
}

String? _readEntry(Map<String, ArchiveFile> entries, String path) {
  final file = entries[path];
  if (file == null) return null;
  try {
    final data = file.readBytes();
    if (data == null) return null;
    return utf8.decode(data, allowMalformed: true);
  } catch (_) {
    return null;
  }
}

String _directoryOf(String path) {
  final index = path.lastIndexOf('/');
  if (index < 0) return '';
  return path.substring(0, index + 1);
}

String _resolveHref(String directory, String href) {
  var clean = href.split('#').first.split('?').first;
  try {
    clean = Uri.decodeFull(clean);
  } catch (_) {
    // Keep the raw href when it is not valid percent-encoding.
  }
  if (clean.startsWith('/')) {
    return _normalizePath(clean.substring(1));
  }
  return _normalizePath('$directory$clean');
}

String _normalizePath(String path) {
  final replaced = path.replaceAll('\\', '/');
  final parts = <String>[];
  for (final part in replaced.split('/')) {
    if (part.isEmpty || part == '.') continue;
    if (part == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else {
      parts.add(part);
    }
  }
  return parts.join('/');
}

String _htmlToText(String html) {
  var source = html;
  source = source.replaceAll(
    RegExp(r'<(script|style|head)[^>]*>[\s\S]*?</\1>', caseSensitive: false),
    ' ',
  );
  source = source.replaceAll(
    RegExp(r'<br\s*/?>', caseSensitive: false),
    '\n',
  );
  source = source.replaceAll(
    RegExp(
      r'</(?:p|div|h[1-6]|li|tr|section|article|blockquote|pre)>',
      caseSensitive: false,
    ),
    '\n',
  );
  source = source.replaceAll(RegExp(r'<hr\s*/?>', caseSensitive: false), '\n');
  try {
    final fragment = html_parser.parseFragment(source);
    return _cleanText(fragment.text ?? '');
  } catch (_) {
    return _cleanText(source.replaceAll(RegExp(r'<[^>]+>'), ' '));
  }
}

String _cleanText(String input) {
  var text = input
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll('\u0000', '')
      .replaceAll('\u200B', '')
      .replaceAll('\u000C', '\n\n');
  final lines = text.split('\n').map((line) {
    return line
        .replaceAll(RegExp(r'^[ \t]+'), '')
        .replaceAll(RegExp(r'[ \t]+$'), '');
  });
  text = lines.join('\n');
  text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return text.trim();
}

List<BookChapter> buildImportedChapters(String text) {
  final lines = text.split('\n');
  final headingPattern = RegExp(
    r'^(?:الفصل|الباب|المبحث|المقامة|القصة|الجزء|المقدمة|الخاتمة)(?:\s|:|$)',
  );
  final headings = <int>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isNotEmpty && line.length <= 70 && headingPattern.hasMatch(line)) {
      headings.add(i);
    }
  }
  if (headings.length < 2) {
    return [BookChapter('النص الكامل', text)];
  }
  final chapters = <BookChapter>[];
  final firstHeading = headings.first;
  if (firstHeading > 0) {
    final intro = lines.sublist(0, firstHeading).join('\n').trim();
    if (intro.isNotEmpty) chapters.add(BookChapter('البداية', intro));
  }
  for (var h = 0; h < headings.length; h++) {
    final start = headings[h];
    final end = h + 1 < headings.length ? headings[h + 1] : lines.length;
    final title = lines[start].trim();
    final body = lines.sublist(start + 1, end).join('\n').trim();
    chapters.add(BookChapter(title, body));
  }
  return chapters;
}
