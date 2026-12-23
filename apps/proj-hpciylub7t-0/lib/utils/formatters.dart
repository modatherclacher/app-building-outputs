const List<String> _arabicMonths = [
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

const List<String> _arabicWeekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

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

String toArabicDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      buffer.write(_arabicDigits[rune - 0x30]);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

String noteCountLabel(int count) {
  if (count == 0) return 'لا ملاحظات بعد';
  if (count == 1) return 'ملاحظة واحدة';
  if (count == 2) return 'ملاحظتان';
  if (count <= 10) return '${toArabicDigits('$count')} ملاحظات';
  return '${toArabicDigits('$count')} ملاحظة';
}

String resultCountLabel(int count) {
  if (count == 0) return 'لا نتائج';
  if (count == 1) return 'نتيجة واحدة';
  if (count == 2) return 'نتيجتان';
  if (count <= 10) return '${toArabicDigits('$count')} نتائج';
  return '${toArabicDigits('$count')} نتيجة';
}

String formatNoteDate(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  final time = _formatTime(date);

  if (difference == 0) return 'اليوم $time';
  if (difference == 1) return 'أمس $time';
  if (difference > 1 && difference < 7) {
    return '${_arabicWeekdays[date.weekday - 1]} $time';
  }

  final month = _arabicMonths[date.month - 1];
  if (date.year == current.year) {
    return '${toArabicDigits('${date.day}')} $month';
  }
  return '${toArabicDigits('${date.day}')} $month ${toArabicDigits('${date.year}')}';
}

String _formatTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return toArabicDigits('$hour:$minute');
}
