import 'dart:async';

import 'package:flutter/material.dart';

const String kPasscode = '1234';

const List<String> kMonths = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

const List<String> kWeekdays = [
  'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
];

const List<String> kWeekdaysSunFirst = [
  'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت',
];

String two(int n) => n.toString().padLeft(2, '0');

String clockText(DateTime t) => '${two(t.hour)}:${two(t.minute)}';

String dateLabel(DateTime d) =>
    '${kWeekdays[d.weekday - 1]}، ${d.day} ${kMonths[d.month - 1]} ${d.year}';

String fmtDur(Duration d) => '${two(d.inMinutes)}:${two(d.inSeconds % 60)}';

Color hueColor(int hue, {double sat = 0.65, double light = 0.55}) =>
    HSLColor.fromAHSL(1.0, hue.clamp(0, 360).toDouble(), sat, light).toColor();

List<Color> hueGradient(int hue) => [
      hueColor(hue, light: 0.60),
      hueColor(hue, sat: 0.75, light: 0.38),
    ];

class Wallpaper {
  const Wallpaper(this.name, this.colors);
  final String name;
  final List<Color> colors;
}

const List<Wallpaper> kWallpapers = [
  Wallpaper('منتصف الليل', [Color(0xFF0F2027), Color(0xFF2C5364)]),
  Wallpaper('بنفسجي ملكي', [Color(0xFF41295A), Color(0xFF3A1C71)]),
  Wallpaper('جرافيت', [Color(0xFF141E30), Color(0xFF243B55)]),
  Wallpaper('أرجواني داكن', [Color(0xFF42275A), Color(0xFF734D60)]),
  Wallpaper('زمرد', [Color(0xFF134E5E), Color(0xFF71B280)]),
  Wallpaper('فولاذ', [Color(0xFF16222A), Color(0xFF3A6073)]),
  Wallpaper('غروب', [Color(0xFF23074D), Color(0xFFCC5333)]),
  Wallpaper('الفضاء العميق', [Color(0xFF000428), Color(0xFF004E92)]),
];

class CityWeather {
  const CityWeather(this.name, this.emoji, this.condition, this.temp, this.hi,
      this.lo, this.hum, this.wind);
  final String name;
  final String emoji;
  final String condition;
  final int temp;
  final int hi;
  final int lo;
  final int hum;
  final int wind;
}

const List<CityWeather> kCities = [
  CityWeather('الرياض', '☀️', 'صافٍ', 34, 41, 24, 18, 14),
  CityWeather('جدة', '🌤️', 'غائم جزئيًا', 36, 39, 28, 55, 20),
  CityWeather('دبي', '🌡️', 'حار', 38, 42, 29, 40, 10),
  CityWeather('القاهرة', '☀️', 'صافٍ', 28, 31, 19, 35, 18),
  CityWeather('طوكيو', '🌧️', 'أمطار خفيفة', 22, 24, 18, 70, 8),
];

const List<(String, String, int, int)> kWeekForecast = [
  ('الأحد', '☀️', 40, 23),
  ('الاثنين', '🌤️', 38, 22),
  ('الثلاثاء', '⛅', 35, 21),
  ('الأربعاء', '🌤️', 37, 23),
  ('الخميس', '☀️', 42, 25),
  ('الجمعة', '🌫️', 33, 20),
  ('السبت', '🌤️', 36, 22),
];

class Contact {
  Contact({required this.name, required this.phone, required this.hue, this.favorite = false});
  final String name;
  final String phone;
  final int hue;
  bool favorite;
  String get initial => name.isEmpty ? '?' : String.fromCharCode(name.runes.first);
}

class CallEntry {
  CallEntry({required this.name, required this.number, required this.time, this.missed = false});
  final String name;
  final String number;
  final String time;
  final bool missed;
}

class Msg {
  Msg({required this.me, required this.text, required this.time});
  final bool me;
  final String text;
  final String time;
}

class Conversation {
  Conversation({required this.name, required this.emoji, required this.hue, required this.messages, this.unread = 0});
  final String name;
  final String emoji;
  final int hue;
  final List<Msg> messages;
  int unread;
  String get last => messages.isEmpty ? '' : messages.last.text;
  String get lastTime => messages.isEmpty ? '' : messages.last.time;
}

class Note {
  Note({required this.title, required this.body, required this.edited, required this.hue});
  final String title;
  final String body;
  final DateTime edited;
  final int hue;
}

class AlarmItem {
  AlarmItem({required this.hour, required this.minute, required this.label, this.enabled = true});
  int hour;
  int minute;
  String label;
  bool enabled;
  String get timeText => '${two(hour)}:${two(minute)}';
}

class Photo {
  Photo({required this.hue, required this.emoji, required this.label, required this.taken});
  final int hue;
  final String emoji;
  final String label;
  final DateTime taken;
}

class Track {
  const Track(this.title, this.artist, this.emoji, this.hue, this.seconds);
  final String title;
  final String artist;
  final String emoji;
  final int hue;
  final int seconds;
  Duration get length => Duration(seconds: seconds);
}

class CalEvent {
  CalEvent({required this.day, required this.title, required this.emoji});
  final DateTime day;
  final String title;
  final String emoji;
}

class Notif {
  Notif({required this.icon, required this.title, required this.body, required this.time, required this.color});
  final IconData icon;
  final String title;
  final String body;
  final String time;
  final Color color;
}

class AppState extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.system;
  Color accent = const Color(0xFF6C5CE7);
  int wallpaperIndex = 0;
  bool wifi = true;
  bool bluetooth = false;
  bool airplane = false;
  bool dnd = false;
  int battery = 82;
  bool torch = false;

  final List<Contact> contacts = [
    Contact(name: 'سارة أحمد', phone: '0555 120 456', hue: 320, favorite: true),
    Contact(name: 'محمد العلي', phone: '0555 887 210', hue: 210, favorite: true),
    Contact(name: 'نورة سعيد', phone: '0555 340 998', hue: 20, favorite: true),
    Contact(name: 'خالد منصور', phone: '0555 661 034', hue: 150),
    Contact(name: 'ليلى حسن', phone: '0555 512 776', hue: 260),
    Contact(name: 'عمر فاروق', phone: '0555 093 512', hue: 45),
    Contact(name: 'ريم عبدالله', phone: '0555 786 120', hue: 190),
    Contact(name: 'يوسف كمال', phone: '0555 245 889', hue: 110),
    Contact(name: 'هند الزهراني', phone: '0555 908 443', hue: 285),
    Contact(name: 'طارق ناصر', phone: '0555 371 660', hue: 0),
  ];

  final List<CallEntry> callLog = [
    CallEntry(name: 'سارة أحمد', number: '0555 120 456', time: 'اليوم 10:24'),
    CallEntry(name: 'محمد العلي', number: '0555 887 210', time: 'اليوم 09:02'),
    CallEntry(name: '0512 000 111', number: '0512 000 111', time: 'أمس 18:44', missed: true),
    CallEntry(name: 'نورة سعيد', number: '0555 340 998', time: 'أمس 15:31'),
    CallEntry(name: 'خالد منصور', number: '0555 661 034', time: 'أمس 12:09'),
  ];

  final List<Conversation> conversations = [
    Conversation(
      name: 'سارة أحمد',
      emoji: '🌸',
      hue: 320,
      unread: 2,
      messages: [
        Msg(me: false, text: 'أهلاً! كيف كان يومك؟', time: '09:58'),
        Msg(me: true, text: 'كان رائعًا، شكرًا لسؤالك 🌟', time: '10:01'),
        Msg(me: false, text: 'هل نتقابل غدًا على القهوة؟', time: '10:02'),
        Msg(me: false, text: 'المقهى القريب من المكتب ☕', time: '10:02'),
      ],
    ),
    Conversation(
      name: 'محمد العلي',
      emoji: '⚽',
      hue: 210,
      messages: [
        Msg(me: false, text: 'المباراة الساعة 7 مساءً لا تنسى', time: 'أمس'),
        Msg(me: true, text: 'سأكون هناك بالتأكيد 🏟️', time: 'أمس'),
      ],
    ),
    Conversation(
      name: 'عائلة 💛',
      emoji: '🏡',
      hue: 45,
      unread: 1,
      messages: [
        Msg(me: false, text: 'العشاء الجمعة عند الجدة', time: 'أمس'),
        Msg(me: true, text: 'بالتوفيق، سأحضر الحلوى 🍰', time: 'أمس'),
        Msg(me: false, text: 'وننتظر الجميع قبل المغرب 🌇', time: 'أمس'),
      ],
    ),
    Conversation(
      name: 'نورة سعيد',
      emoji: '🎨',
      hue: 20,
      messages: [
        Msg(me: true, text: 'أرسلت لك التصميم الجديد', time: 'الأحد'),
        Msg(me: false, text: 'تصميم مذهل! أحببته 😍', time: 'الأحد'),
      ],
    ),
  ];

  final List<Note> notes = [
    Note(
      title: 'قائمة المشتريات',
      body: 'قهوة عربية\nتمر سكري\nعسل جبلي\nخبز تنور',
      edited: DateTime.now().subtract(const Duration(hours: 2)),
      hue: 45,
    ),
    Note(
      title: 'أفكار للسفر',
      body: '• جزر المالديف في الصيف\n• رحلة برية إلى العلا\n• مخيم في جبال السودة',
      edited: DateTime.now().subtract(const Duration(days: 1)),
      hue: 190,
    ),
    Note(
      title: 'اجتماع الفريق',
      body: 'مراجعة خطة الربع الأول\nتوزيع المهام\nموعد الإطلاق التجريبي',
      edited: DateTime.now().subtract(const Duration(days: 3)),
      hue: 280,
    ),
  ];

  final List<AlarmItem> alarms = [
    AlarmItem(hour: 6, minute: 30, label: 'الاستيقاظ'),
    AlarmItem(hour: 7, minute: 45, label: 'التمرين الرياضي', enabled: false),
    AlarmItem(hour: 22, minute: 0, label: 'تذكير القراءة'),
  ];

  final List<Photo> photos = [
    Photo(hue: 20, emoji: '🌅', label: 'الشروق', taken: DateTime.now().subtract(const Duration(hours: 3))),
    Photo(hue: 190, emoji: '🌊', label: 'البحر', taken: DateTime.now().subtract(const Duration(days: 1))),
    Photo(hue: 330, emoji: '🌸', label: 'الربيع', taken: DateTime.now().subtract(const Duration(days: 1))),
    Photo(hue: 40, emoji: '🐈', label: 'القطط', taken: DateTime.now().subtract(const Duration(days: 2))),
    Photo(hue: 220, emoji: '🏙️', label: 'المدينة', taken: DateTime.now().subtract(const Duration(days: 3))),
    Photo(hue: 120, emoji: '🌲', label: 'الغابة', taken: DateTime.now().subtract(const Duration(days: 4))),
    Photo(hue: 200, emoji: '⛵', label: 'الرحلة', taken: DateTime.now().subtract(const Duration(days: 5))),
    Photo(hue: 340, emoji: '🌺', label: 'الورد', taken: DateTime.now().subtract(const Duration(days: 6))),
    Photo(hue: 30, emoji: '🍦', label: 'مغامرة', taken: DateTime.now().subtract(const Duration(days: 7))),
    Photo(hue: 300, emoji: '🎈', label: 'احتفال', taken: DateTime.now().subtract(const Duration(days: 8))),
    Photo(hue: 60, emoji: '🐕', label: 'صديقي', taken: DateTime.now().subtract(const Duration(days: 9))),
    Photo(hue: 270, emoji: '📷', label: 'ذكريات', taken: DateTime.now().subtract(const Duration(days: 10))),
  ];

  final List<CalEvent> events = [
    CalEvent(day: DateTime.now(), title: 'اجتماع الفريق الأسبوعي', emoji: '💼'),
    CalEvent(day: DateTime.now().add(const Duration(days: 2)), title: 'رحلة إلى العلا', emoji: '✈️'),
    CalEvent(day: DateTime.now().add(const Duration(days: 5)), title: 'عيد ميلاد سارة', emoji: '🎂'),
    CalEvent(day: DateTime.now().add(const Duration(days: 9)), title: 'موعد الطبيب', emoji: '📌'),
  ];

  final List<Notif> notifications = [
    Notif(icon: Icons.chat_bubble_rounded, title: 'رسالة جديدة', body: 'سارة أحمد: هل نتقابل غدًا؟', time: 'قبل 5 دقائق', color: const Color(0xFF6C5CE7)),
    Notif(icon: Icons.system_update_rounded, title: 'تحديث النظام', body: 'إصدار جديد من موبايلي OS متوفر الآن', time: 'قبل ساعة', color: const Color(0xFF0984E3)),
    Notif(icon: Icons.fitness_center_rounded, title: 'تذكير بالتمرين', body: 'حان وقت التمرين الرياضي 💪', time: 'قبل ساعتين', color: const Color(0xFF00B894)),
    Notif(icon: Icons.cloud_rounded, title: 'الطقس', body: 'غروب مشمس اليوم بدرجة 41°', time: 'قبل 4 ساعات', color: const Color(0xFFE17055)),
  ];

  final List<Track> tracks = const [
    Track('أضواء المدينة', 'فرقة الليل', '🌃', 260, 222),
    Track('نسيم البحر', 'رياضيات', '🌊', 190, 198),
    Track('طريق الصحراء', 'أصايل', '🏜️', 30, 245),
    Track('المطر الهادئ', 'لوهافي', '🌧️', 210, 187),
    Track('نجوم الليل', 'لينا جو', '✨', 280, 254),
    Track('قهوة الصباح', 'داندة', '☕', 45, 231),
  ];

  int trackIndex = 0;
  bool playing = false;
  Duration position = Duration.zero;
  Timer? _ticker;

  void notify() => notifyListeners();

  Contact? findContact(String number) {
    final clean = number.replaceAll(' ', '');
    for (final c in contacts) {
      if (c.phone.replaceAll(' ', '') == clean) return c;
    }
    return null;
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notify();
  }

  void setAccent(Color color) {
    accent = color;
    notify();
  }

  void setWallpaper(int index) {
    wallpaperIndex = index;
    notify();
  }

  void toggleTorch() {
    torch = !torch;
    notify();
  }

  void toggleFavorite(Contact c) {
    c.favorite = !c.favorite;
    notify();
  }

  void addContact(String name, String phone) {
    contacts.insert(0, Contact(name: name, phone: phone, hue: (contacts.length * 63) % 360));
    notify();
  }

  void logCall(String name, String number) {
    callLog.insert(0, CallEntry(name: name, number: number, time: 'الآن'));
    notify();
  }

  void openConversation(Conversation c) {
    c.unread = 0;
    notify();
  }

  void sendMessage(Conversation c, String text) {
    c.messages.add(Msg(me: true, text: text, time: clockText(DateTime.now())));
    notify();
    Timer(const Duration(seconds: 2), () {
      c.messages.add(Msg(me: false, text: _autoReply(), time: clockText(DateTime.now())));
      notify();
    });
  }

  static const List<String> _replies = [
    'تمام 👍',
    'وصلتني، شكرًا لك!',
    'أكيد، نتكلم لاحقًا 🙌',
    'ههههه 😂',
    'بإذن الله ✨',
    'فكرة رائعة!',
  ];

  String _autoReply() => _replies[DateTime.now().millisecond % _replies.length];

  void addNote(String title, String body, int hue) {
    notes.insert(0, Note(title: title, body: body, edited: DateTime.now(), hue: hue));
    notify();
  }

  void deleteNote(Note n) {
    notes.remove(n);
    notify();
  }

  void toggleAlarm(AlarmItem a) {
    a.enabled = !a.enabled;
    notify();
  }

  void addAlarm(AlarmItem a) {
    alarms.insert(0, a);
    notify();
  }

  Photo addPhoto(int hue, String emoji, String label) {
    final p = Photo(hue: hue, emoji: emoji, label: label, taken: DateTime.now());
    photos.insert(0, p);
    notify();
    return p;
  }

  void deletePhoto(Photo p) {
    photos.remove(p);
    notify();
  }

  void addEvent(DateTime day, String title, String emoji) {
    events.add(CalEvent(day: DateTime(day.year, day.month, day.day), title: title, emoji: emoji));
    notify();
  }

  void dismissNotif(Notif n) {
    notifications.remove(n);
    notify();
  }

  void clearNotifs() {
    notifications.clear();
    notify();
  }

  Track get currentTrack => tracks[trackIndex];

  void selectTrack(int index) {
    trackIndex = index;
    position = Duration.zero;
    playing = true;
    _startTicker();
    notify();
  }

  void togglePlay() {
    playing = !playing;
    if (playing) {
      _startTicker();
    }
    notify();
  }

  void nextTrack() {
    trackIndex = (trackIndex + 1) % tracks.length;
    position = Duration.zero;
    notify();
  }

  void prevTrack() {
    trackIndex = (trackIndex - 1 + tracks.length) % tracks.length;
    position = Duration.zero;
    notify();
  }

  void seek(Duration d) {
    position = d;
    notify();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!playing) return;
      if (position < currentTrack.length) {
        position = position + const Duration(seconds: 1);
      } else {
        trackIndex = (trackIndex + 1) % tracks.length;
        position = Duration.zero;
      }
      notify();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
