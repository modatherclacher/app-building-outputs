import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../format.dart';
import '../models.dart';

class ImportException implements Exception {
  ImportException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ImportedDraft {
  const ImportedDraft({
    required this.title,
    required this.author,
    required this.formatLabel,
    required this.chapters,
    required this.wordCount,
  });

  final String title;
  final String author;
  final String formatLabel;
  final List<BookChapter> chapters;
  final int wordCount;

  String get preview {
    for (final chapter in chapters) {
      final text = chapter.body.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (text.isNotEmpty) {
        return text.length > 180 ? '${text.substring(0, 180)}…' : text;
      }
    }
    return '';
  }
}

Future<ImportedDraft> parseImportedFile({
  required String fileName,
  required Uint8List bytes,
}) async {
  await Future<void>.delayed(Duration.zero);
  if (bytes.isEmpty) {
    throw ImportException('الملف فارغ، اختر ملفًا يحتوي على نص.');
  }
  final lower = fileName.toLowerCase();
  final baseTitle = _titleFromFileName(fileName);

  if (lower.endsWith('.txt') || lower.endsWith('.md')) {
    final text = _decodePlainText(bytes);
    final chapters = _splitTextIntoChapters(text);
    if (chapters.isEmpty) {
      throw ImportException('لم نعثر على نص داخل الملف.');
    }
    return ImportedDraft(
      title: baseTitle,
      author: 'مؤلف غير معروف',
      formatLabel: 'TXT',
      chapters: chapters,
      wordCount: _countWords(chapters),
    );
  }

  if (lower.endsWith('.epub')) {
    return _parseEpub(bytes, fallbackTitle: baseTitle);
  }

  if (lower.endsWith('.pdf')) {
    return _parsePdf(bytes, fallbackTitle: baseTitle);
  }

  throw ImportException(
    'صيغة الملف غير مدعومة. اختر ملفًا بصيغة PDF أو EPUB أو TXT.',
  );
}

List<BookChapter> chaptersFromPastedText(String rawText) {
  final text = rawText.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
  if (text.isEmpty) return const [];
  return _splitTextIntoChapters(text);
}

String _titleFromFileName(String fileName) {
  var name = fileName.replaceAll('\\', '/').split('/').last;
  final dot = name.lastIndexOf('.');
  if (dot > 0) name = name.substring(0, dot);
  name = name.replaceAll(RegExp(r'[_-]+'), ' ').trim();
  return name.isEmpty ? 'كتاب بلا عنوان' : name;
}

int _countWords(List<BookChapter> chapters) =>
    chapters.fold(0, (sum, chapter) => sum + _wordCount(chapter.body));

int _wordCount(String text) =>
    text.split(RegExp(r'\s+')).where((word) => word.trim().isNotEmpty).length;

String _normalizeText(String input) {
  var text = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  text = text.replaceAll(RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F]'), '');
  text = text.replaceAll(RegExp(r'[ \t\u00A0]+'), ' ');
  text = text.replaceAll(RegExp(r' *\n *'), '\n');
  text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return text.trim();
}

final RegExp _headingPattern = RegExp(
  r'^(?:الفصل|الباب|الحلقة|القسم|المقامة|الليلة|قصيدة|فصل|باب|مقدمة|خاتمة|تمهيد|الجزء)',
);

List<BookChapter> _splitTextIntoChapters(String raw) {
  final text = _normalizeText(raw);
  if (text.isEmpty) return const [];

  final paragraphs = text
      .split(RegExp(r'\n\s*\n'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  if (paragraphs.isEmpty) return const [];

  final hasHeadings = paragraphs.any(
    (p) => p.length <= 70 && !p.contains('\n') && _headingPattern.hasMatch(p),
  );

  if (hasHeadings) {
    final chapters = <BookChapter>[];
    String? currentTitle;
    final buffer = <String>[];
    void flush() {
      final body = _normalizeText(buffer.join('\n\n'));
      if (body.isNotEmpty) {
        chapters.add(
          BookChapter(
            title: currentTitle ?? 'البداية',
            body: body,
          ),
        );
      }
      buffer.clear();
    }

    for (final paragraph in paragraphs) {
      final isHeading = paragraph.length <= 70 &&
          !paragraph.contains('\n') &&
          _headingPattern.hasMatch(paragraph);
      if (isHeading) {
        if (buffer.isNotEmpty || currentTitle != null) flush();
        currentTitle = paragraph.replaceAll(RegExp(r'\s+'), ' ').trim();
      } else {
        buffer.add(paragraph);
      }
    }
    if (buffer.isNotEmpty || currentTitle != null) flush();
    if (chapters.isNotEmpty) return chapters;
  }

  const maxChars = 1900;
  final chapters = <BookChapter>[];
  final buffer = <String>[];
  var length = 0;

  void flush() {
    final body = _normalizeText(buffer.join('\n\n'));
    if (body.isEmpty) return;
    final index = chapters.length + 1;
    chapters.add(
      BookChapter(
        title: chapters.isEmpty ? 'النص الكامل' : 'الجزء ${arDigits(index)}',
        body: body,
      ),
    );
    buffer.clear();
    length = 0;
  }

  for (final paragraph in paragraphs) {
    if (length > 0 && length + paragraph.length > maxChars) flush();
    if (paragraph.length > maxChars * 2) {
      final sentences = paragraph.split(RegExp(r'(?<=[.!؟?])\s+'));
      for (final sentence in sentences) {
        if (length > 0 && length + sentence.length > maxChars) flush();
        buffer.add(sentence.trim());
        length += sentence.length;
      }
      flush();
      continue;
    }
    buffer.add(paragraph);
    length += paragraph.length;
  }
  flush();

  if (chapters.length > 1 && chapters.first.body.length < 40) {
    chapters.removeAt(0);
    for (var i = 0; i < chapters.length; i++) {
      chapters[i] = BookChapter(
        title: i == 0 ? 'النص الكامل' : 'الجزء ${arDigits(i + 1)}',
        body: chapters[i].body,
      );
    }
  }
  return chapters;
}

String _decodePlainText(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF) {
    return utf8.decode(bytes.sublist(3), allowMalformed: true);
  }
  if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
    return _decodeUtf16(bytes.sublist(2), littleEndian: true);
  }
  if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
    return _decodeUtf16(bytes.sublist(2), littleEndian: false);
  }
  return utf8.decode(bytes, allowMalformed: true);
}

String _decodeUtf16(List<int> bytes, {required bool littleEndian}) {
  final buffer = StringBuffer();
  for (var i = 0; i + 1 < bytes.length; i += 2) {
    final code = littleEndian
        ? bytes[i] | (bytes[i + 1] << 8)
        : (bytes[i] << 8) | bytes[i + 1];
    buffer.writeCharCode(code);
  }
  return buffer.toString();
}

String _decodeUtf16BeBytes(List<int> bytes) {
  final buffer = StringBuffer();
  for (var i = 0; i + 1 < bytes.length; i += 2) {
    buffer.writeCharCode((bytes[i] << 8) | bytes[i + 1]);
  }
  return buffer.toString();
}

Future<ImportedDraft> _parseEpub(
  Uint8List bytes, {
  required String fallbackTitle,
}) async {
  late final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw ImportException('تعذر فتح ملف EPUB. تأكد من أن الملف سليم.');
  }

  final files = <String, ArchiveFile>{};
  for (final file in archive.files) {
    if (file.isFile) files[file.name] = file;
  }
  if (files.isEmpty) {
    throw ImportException('ملف EPUB فارغ أو تالف.');
  }

  String? opfPath;
  final container = files['META-INF/container.xml'];
  if (container != null) {
    try {
      final xml = XmlDocument.parse(
        utf8.decode(container.readBytes() ?? const [], allowMalformed: true),
      );
      for (final element in xml.descendants.whereType<XmlElement>()) {
        if (element.name.local == 'rootfile') {
          final path = element.getAttribute('full-path');
          if (path != null && path.isNotEmpty) {
            opfPath = path;
            break;
          }
        }
      }
    } catch (_) {
      opfPath = null;
    }
  }
  opfPath ??= files.keys.firstWhere(
    (name) => name.toLowerCase().endsWith('.opf'),
    orElse: () => '',
  );
  if (opfPath.isEmpty || !files.containsKey(opfPath)) {
    throw ImportException('لم نعثر على ملف الفهرس داخل EPUB.');
  }

  XmlDocument opf;
  try {
    opf = XmlDocument.parse(
      utf8.decode(files[opfPath]!.readBytes() ?? const [], allowMalformed: true),
    );
  } catch (_) {
    throw ImportException('تعذر قراءة فهرس EPUB.');
  }

  String? title;
  String? author;
  for (final element in opf.descendants.whereType<XmlElement>()) {
    final local = element.name.local;
    if (local == 'title' && title == null) {
      final value = element.innerText.trim();
      if (value.isNotEmpty) title = value;
    }
    if (local == 'creator' && author == null) {
      final value = element.innerText.trim();
      if (value.isNotEmpty) author = value;
    }
  }

  final manifest = <String, String>{};
  for (final element in opf.descendants.whereType<XmlElement>()) {
    if (element.name.local == 'item') {
      final id = element.getAttribute('id');
      final href = element.getAttribute('href');
      if (id != null && href != null) manifest[id] = href;
    }
  }

  final baseDir = opfPath.contains('/')
      ? opfPath.substring(0, opfPath.lastIndexOf('/'))
      : '';
  final spineHrefs = <String>[];
  for (final element in opf.descendants.whereType<XmlElement>()) {
    if (element.name.local == 'itemref') {
      final idref = element.getAttribute('idref');
      final href = idref == null ? null : manifest[idref];
      if (href != null) {
        spineHrefs.add(_resolveArchivePath(baseDir, href));
      }
    }
  }

  if (spineHrefs.isEmpty) {
    spineHrefs.addAll(
      manifest.values
          .map((href) => _resolveArchivePath(baseDir, href))
          .where((path) {
        final lower = path.toLowerCase();
        return lower.endsWith('.xhtml') ||
            lower.endsWith('.html') ||
            lower.endsWith('.htm');
      }),
    );
  }

  final chapters = <BookChapter>[];
  for (final path in spineHrefs) {
    ArchiveFile? file = files[path];
    if (file == null) {
      try {
        file = files[Uri.decodeFull(path)];
      } catch (_) {
        file = null;
      }
    }
    if (file == null) {
      final lowerPath = path.toLowerCase();
      for (final entry in files.entries) {
        if (entry.key.toLowerCase() == lowerPath) {
          file = entry.value;
          break;
        }
      }
    }
    if (file == null) continue;
    final html = utf8.decode(
      file.readBytes() ?? const [],
      allowMalformed: true,
    );
    final body = _stripHtml(html);
    if (body.isEmpty) continue;
    final rawTitle = _extractHtmlTitle(html);
    final cleanTitle = rawTitle == null || rawTitle.isEmpty
        ? 'الفصل ${arDigits(chapters.length + 1)}'
        : rawTitle;
    chapters.add(BookChapter(title: cleanTitle, body: body));
  }

  if (chapters.isEmpty) {
    throw ImportException(
      'لم نعثر على نص داخل EPUB. قد يكون الملف محميًا أو لا يحتوي على فصول نصية.',
    );
  }

  return ImportedDraft(
    title: title ?? fallbackTitle,
    author: author ?? 'مؤلف غير معروف',
    formatLabel: 'EPUB',
    chapters: chapters,
    wordCount: _countWords(chapters),
  );
}

String _resolveArchivePath(String baseDir, String href) {
  var clean = href;
  final hash = clean.indexOf('#');
  if (hash >= 0) clean = clean.substring(0, hash);
  try {
    clean = Uri.decodeFull(clean);
  } catch (_) {
    // Keep the raw value when it contains a stray percent sign.
  }
  final segments = <String>[];
  if (baseDir.isNotEmpty) {
    segments.addAll(baseDir.split('/').where((s) => s.isNotEmpty));
  }
  for (final part in clean.split('/')) {
    if (part.isEmpty || part == '.') continue;
    if (part == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else {
      segments.add(part);
    }
  }
  return segments.join('/');
}

String? _extractHtmlTitle(String html) {
  for (final tag in ['h1', 'h2', 'h3', 'title']) {
    final match = RegExp(
      '<$tag[^>]*>([\\s\\S]*?)</$tag>',
      caseSensitive: false,
    ).firstMatch(html);
    if (match != null) {
      final value = _decodeHtmlEntities(
        match.group(1)!.replaceAll(RegExp(r'<[^>]+>'), ' '),
      ).replaceAll(RegExp(r'\s+'), ' ').trim();
      if (value.isNotEmpty &&
          value.length <= 90 &&
          value.toLowerCase() != 'unknown' &&
          !value.toLowerCase().contains('table of contents')) {
        return value;
      }
    }
  }
  return null;
}

String _stripHtml(String html) {
  var text = html;
  text = text.replaceAll(
    RegExp(r'<script[\s\S]*?</script>', caseSensitive: false),
    ' ',
  );
  text = text.replaceAll(
    RegExp(r'<style[\s\S]*?</style>', caseSensitive: false),
    ' ',
  );
  final bodyMatch = RegExp(
    r'<body[^>]*>([\s\S]*?)</body>',
    caseSensitive: false,
  ).firstMatch(text);
  if (bodyMatch != null) text = bodyMatch.group(1)!;

  text = text.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
  text = text.replaceAll(
    RegExp(
      r'</?(?:p|div|h[1-6]|li|ul|ol|tr|td|th|section|article|blockquote|header|footer|aside)[^>]*>',
      caseSensitive: false,
    ),
    '\n\n',
  );
  text = text.replaceAll(RegExp(r'<[^>]+>'), ' ');
  text = _decodeHtmlEntities(text);
  final lines = text.split('\n').map((line) {
    return line.replaceAll(RegExp(r'[ \t\u00A0]+'), ' ').trim();
  }).join('\n');
  return _normalizeText(lines);
}

String _decodeHtmlEntities(String input) {
  const named = <String, String>{
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'nbsp': ' ',
    'hellip': '…',
    'mdash': '—',
    'ndash': '–',
    'lsquo': '‘',
    'rsquo': '’',
    'ldquo': '“',
    'rdquo': '”',
    'copy': '©',
  };
  var text = input.replaceAllMapped(
    RegExp(r'&#x([0-9a-fA-F]+);'),
    (match) {
      final value = int.tryParse(match.group(1)!, radix: 16);
      return value == null ? match.group(0)! : String.fromCharCode(value);
    },
  );
  text = text.replaceAllMapped(
    RegExp(r'&#([0-9]+);'),
    (match) {
      final value = int.tryParse(match.group(1)!);
      return value == null ? match.group(0)! : String.fromCharCode(value);
    },
  );
  return text.replaceAllMapped(RegExp(r'&([a-zA-Z]+);'), (match) {
    return named[match.group(1)!.toLowerCase()] ?? match.group(0)!;
  });
}

Future<ImportedDraft> _parsePdf(
  Uint8List bytes, {
  required String fallbackTitle,
}) async {
  final raw = String.fromCharCodes(bytes);
  final streams = <String>[];
  final streamPattern = RegExp(r'stream\r?\n');
  final endPattern = RegExp(r'endstream');
  var cursor = 0;

  while (cursor < raw.length) {
    final startMatch = streamPattern.firstMatch(raw.substring(cursor));
    if (startMatch == null) break;
    final dataStart = cursor + startMatch.end;
    final endMatch = endPattern.firstMatch(raw.substring(dataStart));
    if (endMatch == null) break;
    var dataEnd = dataStart + endMatch.start;
    cursor = dataStart + endMatch.end;

    if (dataEnd <= dataStart) continue;
    var dictStart = dataStart - 700;
    if (dictStart < 0) dictStart = 0;
    final dict = raw.substring(dictStart, dataStart);

    if (dict.contains('/Image') ||
        dict.contains('/DCTDecode') ||
        dict.contains('/JPXDecode') ||
        dict.contains('/FontFile')) {
      continue;
    }

    var data = bytes.sublist(dataStart, dataEnd);
    var trimEnd = data.length;
    while (trimEnd > 0 &&
        (data[trimEnd - 1] == 10 || data[trimEnd - 1] == 13)) {
      trimEnd--;
    }
    if (trimEnd != data.length) data = data.sublist(0, trimEnd);

    Uint8List? decoded;
    if (dict.contains('/FlateDecode')) {
      try {
        decoded = const ZLibDecoder().decodeBytes(
          data,
          throwOnError: false,
          maxOutputSize: 6 * 1024 * 1024,
        );
      } catch (_) {
        try {
          decoded = const ZLibDecoder().decodeBytes(
            data,
            raw: true,
            throwOnError: false,
            maxOutputSize: 6 * 1024 * 1024,
          );
        } catch (_) {
          decoded = null;
        }
      }
    } else {
      decoded = data;
    }
    if (decoded == null || decoded.isEmpty) continue;
    streams.add(latin1.decode(decoded, allowInvalid: true));
  }

  if (streams.isEmpty) {
    throw ImportException(
      'تعذر قراءة محتوى PDF. تأكد من أن الملف نصي وليس صورًا ممسوحة ضوئيًا.',
    );
  }

  final cmap = <String, String>{};
  final keyLengths = <int>{};
  for (final stream in streams) {
    if (stream.contains('beginbfchar') || stream.contains('beginbfrange')) {
      _parseCmap(stream, cmap, keyLengths);
    }
  }

  final lines = <String>[];
  for (final stream in streams) {
    if (!stream.contains('BT') || !stream.contains('ET')) continue;
    _extractPdfText(stream, cmap, keyLengths, lines);
  }

  var text = lines.join('\n');
  text = _normalizeText(text);
  final letterCount = RegExp(r'[\u0600-\u06FFA-Za-z]').allMatches(text).length;
  if (letterCount < 24) {
    throw ImportException(
      'لم نتمكن من استخراج نص كافٍ من PDF. قد يكون الملف عبارة عن صور ممسوحة ضوئيًا؛ جرّب TXT أو EPUB أو الصق النص يدويًا.',
    );
  }

  final chapters = _splitTextIntoChapters(text);
  if (chapters.isEmpty) {
    throw ImportException('لم نعثر على نص داخل ملف PDF.');
  }
  return ImportedDraft(
    title: fallbackTitle,
    author: 'مؤلف غير معروف',
    formatLabel: 'PDF',
    chapters: chapters,
    wordCount: _countWords(chapters),
  );
}

void _parseCmap(String source, Map<String, String> cmap, Set<int> keyLengths) {
  final charBlock = RegExp(r'beginbfchar([\s\S]*?)endbfchar');
  for (final block in charBlock.allMatches(source)) {
    final pair = RegExp(r'<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>');
    for (final match in pair.allMatches(block.group(1)!)) {
      final key = match.group(1)!.toUpperCase();
      final value = _hexToUnicode(match.group(2)!);
      if (value.isNotEmpty) {
        cmap[key] = value;
        keyLengths.add(key.length);
      }
    }
  }

  final rangeBlock = RegExp(r'beginbfrange([\s\S]*?)endbfrange');
  for (final block in rangeBlock.allMatches(source)) {
    final rangePattern = RegExp(
      r'<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>\s*(?:<([0-9A-Fa-f]+)>|\[([\s\S]*?)\])',
    );
    for (final match in rangePattern.allMatches(block.group(1)!)) {
      final startHex = match.group(1)!;
      final endHex = match.group(2)!;
      final start = int.tryParse(startHex, radix: 16);
      final end = int.tryParse(endHex, radix: 16);
      if (start == null || end == null) continue;
      final width = startHex.length;
      final count = (end - start).clamp(0, 1024).toInt();
      final destHex = match.group(3);
      final arrayBody = match.group(4);
      final arrayValues = arrayBody == null
          ? const <String>[]
          : RegExp(r'<([0-9A-Fa-f]+)>')
              .allMatches(arrayBody)
              .map((m) => m.group(1)!)
              .toList();

      for (var i = 0; i <= count; i++) {
        String destination = '';
        if (destHex != null) {
          destination = _incrementHexString(destHex, i);
        } else if (i < arrayValues.length) {
          destination = arrayValues[i];
        }
        if (destination.isEmpty) continue;
        final key = (start + i).toRadixString(16).toUpperCase().padLeft(
              width,
              '0',
            );
        final value = _hexToUnicode(destination);
        if (value.isNotEmpty) {
          cmap[key] = value;
          keyLengths.add(width);
        }
      }
    }
  }
}

String _incrementHexString(String hex, int delta) {
  final value = int.tryParse(hex, radix: 16);
  if (value == null) return '';
  final next = value + delta;
  final width = hex.length;
  final text = next.toRadixString(16).toUpperCase();
  return text.length >= width ? text : text.padLeft(width, '0');
}

String _hexToUnicode(String hex) {
  var clean = hex.replaceAll(RegExp(r'\s+'), '');
  if (clean.length.isOdd) clean = '${clean}0';
  final bytes = <int>[];
  for (var i = 0; i + 1 < clean.length; i += 2) {
    final value = int.tryParse(clean.substring(i, i + 2), radix: 16);
    if (value == null) return '';
    bytes.add(value);
  }
  final buffer = StringBuffer();
  for (var i = 0; i + 1 < bytes.length; i += 2) {
    final code = (bytes[i] << 8) | bytes[i + 1];
    if (code == 0) continue;
    buffer.writeCharCode(code);
  }
  return buffer.toString();
}

void _extractPdfText(
  String stream,
  Map<String, String> cmap,
  Set<int> keyLengths,
  List<String> output,
) {
  final blockPattern = RegExp(r'BT([\s\S]*?)ET');
  final tokenPattern = RegExp(
    r'''\((?:\\.|[^\\()])*\)|<[0-9A-Fa-f\s]+>|\[|\]|[-+]?\d*\.?\d+|[A-Za-z*'"]+''',
  );

  for (final block in blockPattern.allMatches(stream)) {
    final content = block.group(1)!;
    final inArray = <String>[];
    String? lastString;
    var arrayDepth = 0;

    for (final tokenMatch in tokenPattern.allMatches(content)) {
      final token = tokenMatch.group(0)!;
      if (token == '[') {
        arrayDepth++;
        inArray.clear();
        continue;
      }
      if (token == ']') {
        if (arrayDepth > 0) arrayDepth--;
        continue;
      }
      if (token.startsWith('(')) {
        final decoded = _decodePdfLiteral(token, cmap, keyLengths);
        if (arrayDepth > 0) {
          inArray.add(decoded);
        } else {
          lastString = decoded;
        }
        continue;
      }
      if (token.startsWith('<') && token.endsWith('>')) {
        final decoded = _decodePdfHex(
          token.substring(1, token.length - 1),
          cmap,
          keyLengths,
        );
        if (arrayDepth > 0) {
          inArray.add(decoded);
        } else {
          lastString = decoded;
        }
        continue;
      }
      final isNumber = RegExp(r'^[-+]?\d*\.?\d+$').hasMatch(token);
      if (isNumber) continue;

      switch (token) {
        case 'Tj':
          if (lastString != null) output.add(lastString);
          lastString = null;
          break;
        case 'TJ':
          output.add(inArray.join());
          inArray.clear();
          lastString = null;
          break;
        case "'":
        case '"':
          if (lastString != null) output.add(lastString);
          lastString = null;
          break;
      }
    }
  }
}

String _decodePdfLiteral(
  String token,
  Map<String, String> cmap,
  Set<int> keyLengths,
) {
  var content = token.substring(1, token.length - 1);
  final bytes = <int>[];
  for (var i = 0; i < content.length; i++) {
    final char = content[i];
    if (char != '\\') {
      bytes.add(content.codeUnitAt(i) & 0xFF);
      continue;
    }
    if (i + 1 >= content.length) break;
    i++;
    final next = content[i];
    switch (next) {
      case 'n':
        bytes.add(10);
        break;
      case 'r':
        bytes.add(13);
        break;
      case 't':
        bytes.add(9);
        break;
      case 'b':
        bytes.add(8);
        break;
      case 'f':
        bytes.add(12);
        break;
      case '(':
      case ')':
      case '\\':
        bytes.add(next.codeUnitAt(0));
        break;
      case '\n':
        break;
      case '\r':
        if (i + 1 < content.length && content[i + 1] == '\n') i++;
        break;
      default:
        if (RegExp(r'[0-7]').hasMatch(next)) {
          var octal = next;
          var consumed = 0;
          while (consumed < 2 &&
              i + 1 < content.length &&
              RegExp(r'[0-7]').hasMatch(content[i + 1])) {
            i++;
            octal += content[i];
            consumed++;
          }
          bytes.add(int.parse(octal, radix: 8) & 0xFF);
        } else {
          bytes.add(next.codeUnitAt(0) & 0xFF);
        }
    }
  }
  return _decodePdfBytes(bytes, cmap, keyLengths);
}

String _decodePdfHex(
  String hex,
  Map<String, String> cmap,
  Set<int> keyLengths,
) {
  var clean = hex.replaceAll(RegExp(r'\s+'), '');
  if (clean.isEmpty) return '';
  if (clean.length.isOdd) clean = '${clean}0';
  if (cmap.isNotEmpty && keyLengths.isNotEmpty) {
    final lengths = keyLengths.toList()..sort();
    final buffer = StringBuffer();
    var position = 0;
    while (position < clean.length) {
      var matched = false;
      for (final length in lengths) {
        if (position + length > clean.length) continue;
        final key = clean.substring(position, position + length).toUpperCase();
        final value = cmap[key];
        if (value != null) {
          buffer.write(value);
          position += length;
          matched = true;
          break;
        }
      }
      if (!matched) {
        position += lengths.last;
      }
    }
    if (buffer.isNotEmpty) return buffer.toString();
  }

  final bytes = <int>[];
  for (var i = 0; i + 1 < clean.length; i += 2) {
    final value = int.tryParse(clean.substring(i, i + 2), radix: 16);
    if (value != null) bytes.add(value);
  }
  return _decodePdfBytes(bytes, const {}, const {});
}

String _decodePdfBytes(
  List<int> bytes,
  Map<String, String> cmap,
  Set<int> keyLengths,
) {
  if (bytes.isEmpty) return '';
  if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
    return _decodeUtf16BeBytes(bytes.sublist(2));
  }
  if (cmap.isNotEmpty && keyLengths.isNotEmpty) {
    final hex = bytes
        .map((b) => b.toRadixString(16).toUpperCase().padLeft(2, '0'))
        .join();
    final lengths = keyLengths.toList()..sort();
    final buffer = StringBuffer();
    var position = 0;
    while (position < hex.length) {
      var matched = false;
      for (final length in lengths) {
        if (position + length > hex.length) continue;
        final key = hex.substring(position, position + length);
        final value = cmap[key];
        if (value != null) {
          buffer.write(value);
          position += length;
          matched = true;
          break;
        }
      }
      if (!matched) position += lengths.last;
    }
    if (buffer.isNotEmpty) return buffer.toString();
  }

  if (bytes.length.isEven && bytes.length >= 2) {
    var arabicPairs = 0;
    for (var i = 0; i + 1 < bytes.length; i += 2) {
      final code = (bytes[i] << 8) | bytes[i + 1];
      if ((code >= 0x0600 && code <= 0x06FF) ||
          (code >= 0x0750 && code <= 0x077F) ||
          (code >= 0xFB50 && code <= 0xFDFF) ||
          (code >= 0xFE70 && code <= 0xFEFF)) {
        arabicPairs++;
      }
    }
    if (arabicPairs > 0 && arabicPairs * 2 >= bytes.length ~/ 2) {
      return _decodeUtf16BeBytes(bytes);
    }
  }
  return latin1.decode(bytes, allowInvalid: true);
}
