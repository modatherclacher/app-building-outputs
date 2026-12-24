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

String arDigits(Object value) {
  final text = value.toString();
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 48 && rune <= 57) {
      buffer.write(_arabicDigits[rune - 48]);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

String percentLabel(double fraction) {
  final value = (fraction.clamp(0.0, 1.0) * 100).round();
  return '${arDigits(value)}٪';
}

String formatClock(double totalSeconds) {
  final seconds = totalSeconds.isFinite ? totalSeconds.floor() : 0;
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = secs.toString().padLeft(2, '0');
  if (hours > 0) {
    return arDigits('$hours:$mm:$ss');
  }
  return arDigits('$mm:$ss');
}

String formatListenLength(int totalSeconds) {
  if (totalSeconds <= 0) return '٠ دقيقة';
  final hours = totalSeconds ~/ 3600;
  final minutes = ((totalSeconds % 3600) / 60).round();
  if (hours > 0 && minutes > 0) {
    return '${arDigits(hours)} س ${arDigits(minutes)} د';
  }
  if (hours > 0) return '${arDigits(hours)} ساعة';
  if (minutes < 1) return 'أقل من دقيقة';
  return '${arDigits(minutes)} دقيقة';
}

String formatReadingMinutes(int minutes) {
  if (minutes < 1) return 'أقل من دقيقة';
  if (minutes < 60) return '${arDigits(minutes)} دقيقة';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (rest == 0) return '${arDigits(hours)} ساعة';
  return '${arDigits(hours)} س ${arDigits(rest)} د';
}

String lastReadLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return 'اليوم';
  if (diff == 1) return 'أمس';
  if (diff < 7) return 'منذ ${arDigits(diff)} أيام';
  if (diff < 30) {
    final weeks = diff ~/ 7;
    if (weeks == 1) return 'منذ أسبوع';
    if (weeks == 2) return 'منذ أسبوعين';
    return 'منذ ${arDigits(weeks)} أسابيع';
  }
  return 'منذ ${arDigits(diff ~/ 30)} شهر';
}

String compactNumber(int value) {
  if (value >= 1000) {
    return '${arDigits((value / 1000).toStringAsFixed(1))} ألف';
  }
  return arDigits(value);
}
