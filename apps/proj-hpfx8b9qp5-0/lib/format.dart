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

const List<String> _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String toArabicDigits(Object value) {
  final source = value.toString();
  final buffer = StringBuffer();
  for (final rune in source.runes) {
    if (rune >= 48 && rune <= 57) {
      buffer.write(_arabicDigits[rune - 48]);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

String arabicDate(DateTime date) {
  final weekday = _weekdays[(date.weekday - 1).clamp(0, 6)];
  final month = _months[(date.month - 1).clamp(0, 11)];
  return '$weekday ${toArabicDigits(date.day)} $month';
}

String greetingFor(DateTime date) {
  return date.hour >= 5 && date.hour < 12 ? 'صباح الخير' : 'مساء الخير';
}

String minutesLabel(int minutes) {
  if (minutes == 1) return 'دقيقة واحدة';
  if (minutes == 2) return 'دقيقتان';
  if (minutes >= 3 && minutes <= 10) return '${toArabicDigits(minutes)} دقائق';
  return '${toArabicDigits(minutes)} دقيقة';
}

String storyCountLabel(int count) {
  if (count <= 0) return 'لا قصص';
  if (count == 1) return 'قصة واحدة';
  if (count == 2) return 'قصتان';
  if (count <= 10) return '${toArabicDigits(count)} قصص';
  return '${toArabicDigits(count)} قصة';
}

String sourceCountLabel(int count) {
  if (count <= 0) return 'بلا مصادر';
  if (count == 1) return 'مصدر واحد';
  if (count == 2) return 'مصدران';
  if (count <= 10) return '${toArabicDigits(count)} مصادر';
  return '${toArabicDigits(count)} مصدرًا';
}

String percentLabel(double value) {
  return '${toArabicDigits((value.clamp(0, 1) * 100).round())}٪';
}
