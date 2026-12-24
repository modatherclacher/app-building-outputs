const List<String> _arabicDigits = [
  '٠',
  '١',
  '٢',
  '٣',
  '٤',
  '٥',
  '٦',
  '٧',
  '٨',
  '٩',
];

String arDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 48 && rune <= 57) {
      buffer.write(_arabicDigits[rune - 48]);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

String arNum(num value) => arDigits(value.toString());

String groupedNumber(int value) {
  final raw = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) {
      buffer.write('٬');
    }
    buffer.write(_arabicDigits[raw.codeUnitAt(i) - 48]);
  }
  return buffer.toString();
}

String formatClock(int totalSeconds) {
  final seconds = totalSeconds < 0 ? 0 : totalSeconds;
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  if (h > 0) {
    return arDigits('$h:${two(m)}:${two(s)}');
  }
  return arDigits('${two(m)}:${two(s)}');
}

String formatDurationLong(int totalSeconds) {
  final seconds = totalSeconds < 0 ? 0 : totalSeconds;
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  if (h > 0) {
    return m > 0 ? '${arNum(h)} س ${arNum(m)} د' : '${arNum(h)} س';
  }
  if (m > 0) return '${arNum(m)} د';
  return '${arNum(seconds)} ث';
}

String formatMinutes(int totalMinutes) {
  final minutes = totalMinutes < 0 ? 0 : totalMinutes;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h > 0) {
    return m > 0 ? '${arNum(h)} س ${arNum(m)} د' : '${arNum(h)} س';
  }
  return '${arNum(m)} د';
}

String formatBytes(int bytes) {
  if (bytes <= 0) return '٠ ب';
  const kb = 1024;
  const mb = 1024 * 1024;
  if (bytes >= mb) {
    final value = (bytes / mb).toStringAsFixed(1).replaceAll('.', '٫');
    return '${arDigits(value)} م.ب';
  }
  if (bytes >= kb) {
    return '${arDigits((bytes / kb).toStringAsFixed(0))} ك.ب';
  }
  return '${arNum(bytes)} ب';
}

String normalizeArabic(String input) {
  var text = input.toLowerCase();
  text = text.replaceAll(RegExp(r'[\u064B-\u0652\u0640]'), '');
  text = text.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
  text = text.replaceAll('ى', 'ي');
  text = text.replaceAll('ة', 'ه');
  text = text.replaceAll('ؤ', 'و');
  text = text.replaceAll('ئ', 'ي');
  text = text.replaceAll(RegExp(r'\s+'), ' ');
  return text.trim();
}
