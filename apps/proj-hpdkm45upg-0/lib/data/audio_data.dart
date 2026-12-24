import '../models.dart';

AudioTrack _bookTrack({
  required String id,
  required String bookId,
  required String title,
  required String author,
  required String narrator,
  required int minutes,
  required int paletteIndex,
  required String emoji,
  required String description,
  required List<String> chapterTitles,
}) {
  final duration = minutes * 60;
  final step = chapterTitles.isEmpty ? duration : duration ~/ chapterTitles.length;
  return AudioTrack(
    id: id,
    title: title,
    author: author,
    narrator: narrator,
    description: description,
    durationSeconds: duration,
    paletteIndex: paletteIndex,
    emoji: emoji,
    bookId: bookId,
    chapters: [
      for (var i = 0; i < chapterTitles.length; i++)
        AudioChapter(chapterTitles[i], i * step),
    ],
  );
}

AudioTrack _podcast({
  required String id,
  required String showName,
  required String title,
  required String host,
  required int minutes,
  required int paletteIndex,
  required String emoji,
  required String description,
}) {
  final duration = minutes * 60;
  const parts = ['مقدمة الحلقة', 'الحديث الرئيسي', 'وقفة وقراءة', 'خلاصة'];
  final step = duration ~/ parts.length;
  return AudioTrack(
    id: id,
    title: title,
    author: 'فريق التحرير',
    narrator: host,
    showName: showName,
    description: description,
    durationSeconds: duration,
    paletteIndex: paletteIndex,
    emoji: emoji,
    isPodcast: true,
    chapters: [
      for (var i = 0; i < parts.length; i++) AudioChapter(parts[i], i * step),
    ],
  );
}

final List<AudioTrack> audiobooks = [
  _bookTrack(
    id: 'aud-kalila',
    bookId: 'kalila',
    title: 'كليلة ودمنة',
    author: 'عبد الله بن المقفع',
    narrator: 'فارس الحكيم',
    minutes: 204,
    paletteIndex: 0,
    emoji: '🦁',
    description: 'حكايات الحيوان كاملة بصوتٍ هادئ، من باب الأسد والثور إلى الحمامة المطوقة.',
    chapterTitles: [
      'باب الأسد والثور',
      'باب الفحص عن أمر دمنة',
      'باب الحمامة المطوقة',
      'خاتمة الحكايات',
    ],
  ),
  _bookTrack(
    id: 'aud-layla',
    bookId: 'alf-layla',
    title: 'ألف ليلة وليلة',
    author: 'تراث شعبي',
    narrator: 'مريم الأنصاري',
    minutes: 310,
    paletteIndex: 4,
    emoji: '🪔',
    description: 'ليالٍ من السرد العجيب: شهرزاد، والصياد، والعفريت، وحكايات الملوك والجواري.',
    chapterTitles: [
      'بدء الحكاية',
      'الصياد والعفريت',
      'حكاية الملك يونان والطبيب دوبان',
      'حكاية الحمال مع البنات',
      'حكاية الحصان المسحور',
      'ما حدث في الليلة الأخيرة',
    ],
  ),
  _bookTrack(
    id: 'aud-ghufran',
    bookId: 'ghufran',
    title: 'رسالة الغفران',
    author: 'أبو العلاء المعري',
    narrator: 'خالد السردي',
    minutes: 168,
    paletteIndex: 10,
    emoji: '🌙',
    description: 'رحلة ابن القارح في الجنة والنار، بأسلوبٍ أدائيٍّ يجمع بين الفكاهة والتأمل.',
    chapterTitles: [
      'القدوم إلى الجنة',
      'مع أهل الجنة',
      'في النار',
      'خاتمة الرحلة',
    ],
  ),
  _bookTrack(
    id: 'aud-maqamat',
    bookId: 'maqamat',
    title: 'المقامات',
    author: 'بديع الزمان الهمذاني',
    narrator: 'فارس الحكيم',
    minutes: 185,
    paletteIndex: 8,
    emoji: '🎭',
    description: 'مقامات أبي الفتح الإسكندري كما رواها عيسى بن هشام، بحكاياتها الظريفة وعباراتها البديعة.',
    chapterTitles: [
      'المقامة البغدادية',
      'المقامة الحلوانية',
      'المقامة الساسانية',
      'خاتمة المقامات',
    ],
  ),
  _bookTrack(
    id: 'aud-muqaddimah',
    bookId: 'muqaddimah',
    title: 'المقدمة',
    author: 'ابن خلدون',
    narrator: 'خالد السردي',
    minutes: 270,
    paletteIndex: 3,
    emoji: '🏛️',
    description: 'أصول العمران وأطوار الدولة والعلوم، بصوتٍ واضحٍ يأخذك في رحلةٍ في فكر ابن خلدون.',
    chapterTitles: [
      'في العمران البشري',
      'في أطوار الدولة',
      'في الصنائع والعلوم',
      'في العصبية والملك',
    ],
  ),
  _bookTrack(
    id: 'aud-battuta',
    bookId: 'rifla-battuta',
    title: 'رحلة ابن بطوطة',
    author: 'ابن بطوطة',
    narrator: 'سلمى الرواة',
    minutes: 232,
    paletteIndex: 5,
    emoji: '🧭',
    description: 'من طنجة إلى مكة، ومن دمشق إلى أقصى الأرض، رحلةٌ تُسمع كأنها حكاية.',
    chapterTitles: [
      'من طنجة إلى الإسكندرية',
      'في دمشق',
      'في الحجاز',
      'في بلاد العجم',
      'العودة إلى المغرب',
    ],
  ),
  _bookTrack(
    id: 'aud-hayy',
    bookId: 'hayy',
    title: 'حي بن يقظان',
    author: 'ابن طفيل',
    narrator: 'مريم الأنصاري',
    minutes: 125,
    paletteIndex: 2,
    emoji: '🏝️',
    description: 'قصة الفتى الذي نشأ وحده في جزيرة، فاهتدى بعقله إلى أسرار النفس والعالم.',
    chapterTitles: [
      'النشأة الأولى',
      'النفس والعقل',
      'اللقاء والحقيقة',
      'خاتمة القصة',
    ],
  ),
  _bookTrack(
    id: 'aud-humqa',
    bookId: 'humqa',
    title: 'أخبار الحمقى والمغفلين',
    author: 'أبو الفرج ابن الجوزي',
    narrator: 'خالد السردي',
    minutes: 140,
    paletteIndex: 7,
    emoji: '🤹',
    description: 'نوادر وطرائف من أخبار الحمقى، ممزوجةً بالحكمة والفائدة.',
    chapterTitles: [
      'في الحمق',
      'أخبار طريفة',
      'من المغفلين',
      'دروس من النوادر',
    ],
  ),
  _bookTrack(
    id: 'aud-muallaqat',
    bookId: 'muallaqat',
    title: 'المعلقات',
    author: 'شعراء الجاهلية',
    narrator: 'فارس الحكيم',
    minutes: 105,
    paletteIndex: 3,
    emoji: '🐪',
    description: 'معلقات امرئ القيس وعنترة وزهير، بإلقاءٍ يبرز جرس الكلمات وجمال الصور.',
    chapterTitles: [
      'معلقة امرئ القيس',
      'معلقة عنترة',
      'معلقة زهير',
      'خاتمة المعلقات',
    ],
  ),
  _bookTrack(
    id: 'aud-zujajiya',
    bookId: 'zujajiya',
    title: 'سلطان المدينة الزجاجية',
    author: 'إصدارات المكتبة',
    narrator: 'سلمى الرواة',
    minutes: 135,
    paletteIndex: 2,
    emoji: '🏰',
    description: 'رواية خيالية كاملة عن مروان والمدينة الزجاجية والمرآة التي تريه الحقيقة.',
    chapterTitles: [
      'المدينة التي لا تُرى',
      'الفتى والمرآة',
      'بوابة الرياح',
      'الوزير ذو الوجهين',
      'معركة الفجر',
    ],
  ),
  _bookTrack(
    id: 'aud-makhtuta',
    bookId: 'makhtuta',
    title: 'قضية المخطوطة المفقودة',
    author: 'إصدارات المكتبة',
    narrator: 'مريم الأنصاري',
    minutes: 160,
    paletteIndex: 7,
    emoji: '🔍',
    description: 'رواية بوليسية كاملة: محققة، ومخطوطة نادرة، وسارق يعرف المكتبة أكثر من أصحابها.',
    chapterTitles: [
      'نداء منتصف الليل',
      'غرفة الأرشيف',
      'الخبير والاعتراف',
      'خيوط متقاطعة',
      'الحقيقة',
    ],
  ),
  _bookTrack(
    id: 'aud-sandal',
    bookId: 'sandal',
    title: 'عطر الصندل',
    author: 'إصدارات المكتبة',
    narrator: 'سلمى الرواة',
    minutes: 115,
    paletteIndex: 5,
    emoji: '🌿',
    description: 'رواية قصيرة بروح الأدب السوداني، عن نورة وعودتها إلى بيت جدّها على النيل.',
    chapterTitles: [
      'الرحلة إلى شندي',
      'بيت الجد',
      'حكايات على النيل',
      'الصندل والحنين',
    ],
  ),
];

final List<AudioTrack> podcasts = [
  _podcast(
    id: 'pod-1',
    showName: 'صوت الأدب',
    title: 'لماذا نقرأ الكلاسيكيات؟',
    host: 'مريم الأنصاري',
    minutes: 38,
    paletteIndex: 4,
    emoji: '🎙️',
    description:
        'لماذا تعود القراءات إلى كلاسيكيات الأدب العربي؟ رحلة في أسباب بقاء هذه النصوص وقدرتها على مخاطبة إنسان اليوم.',
  ),
  _podcast(
    id: 'pod-2',
    showName: 'صوت الأدب',
    title: 'الطيب صالح: عبقرية المكان',
    host: 'مريم الأنصاري',
    minutes: 44,
    paletteIndex: 5,
    emoji: '🌍',
    description:
        'قراءة في عالم الطيب صالح الروائي، من القرية إلى المدينة، ومن النيل إلى العالم، مع وقفاتٍ في أعماله الخالدة.',
  ),
  _podcast(
    id: 'pod-3',
    showName: 'رفّ الكتب',
    title: 'ألف ليلة وليلة: حكاية لا تنتهي',
    host: 'خالد السردي',
    minutes: 32,
    paletteIndex: 3,
    emoji: '📚',
    description:
        'كيف تحوّلت حكايات ألف ليلة وليلة إلى ذاكرة إنسانية مشتركة؟ حديث عن شهرزاد والسرد والخيال.',
  ),
  _podcast(
    id: 'pod-4',
    showName: 'رفّ الكتب',
    title: 'الجاحظ وموسوعة العقل العربي',
    host: 'خالد السردي',
    minutes: 41,
    paletteIndex: 0,
    emoji: '📖',
    description:
        'عن الجاحظ الذي ملأ الدنيا علمًا وفكاهة، وعن موسوعيته العجيبة في الحيوان والبخلاء والبيان.',
  ),
  _podcast(
    id: 'pod-5',
    showName: 'سؤال الفكر',
    title: 'ابن خلدون والاقتصاد الحديث',
    host: 'فارس الحكيم',
    minutes: 36,
    paletteIndex: 2,
    emoji: '🧠',
    description:
        'قراءة معاصرة في مقدمة ابن خلدون: العمران، والعصبية، والدولة، وعلاقتها بأسئلة الاقتصاد اليوم.',
  ),
  _podcast(
    id: 'pod-6',
    showName: 'سؤال الفكر',
    title: 'الفلسفة والأدب: حدود اللقاء',
    host: 'فارس الحكيم',
    minutes: 47,
    paletteIndex: 7,
    emoji: '💭',
    description:
        'أين يلتقي الأدب بالفلسفة؟ وكيف تحمل الرواية سؤالًا فكريًا دون أن تتحول إلى محاضرة؟',
  ),
  _podcast(
    id: 'pod-7',
    showName: 'حكايات سودانية',
    title: 'منابع النيل: حكايات الشعوب',
    host: 'سلمى الرواة',
    minutes: 29,
    paletteIndex: 5,
    emoji: '🌊',
    description:
        'حكايات من ضفاف النيل: عادات، وأغانٍ، وحكايات جدّات، عن الإنسان السوداني وذاكرته الممتدة.',
  ),
];

final List<AudioTrack> allAudioTracks = [...audiobooks, ...podcasts];

AudioTrack? audioTrackById(String? id) {
  if (id == null) return null;
  for (final track in allAudioTracks) {
    if (track.id == id) return track;
  }
  return null;
}
