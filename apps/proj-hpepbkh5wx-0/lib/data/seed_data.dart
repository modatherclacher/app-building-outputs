import 'package:flutter/material.dart';

import '../models.dart';

const List<ProductCategory> productCategoryOrder = [
  ProductCategory.gameTopUp,
  ProductCategory.giftCards,
  ProductCategory.subscriptions,
];

List<Product> buildSeedProducts() {
  return const [
    Product(
      id: 'pubg',
      name: 'شحن ببجي موبايل',
      category: ProductCategory.gameTopUp,
      tagline: 'شدات ببجي تصلك بسرعة',
      description:
          'اشحن شدات ببجي موبايل مباشرة إلى حسابك باستخدام معرّف اللاعب. أدخل المعرّف بدقة وسنرسل الشحنة إلى البوت المخصص للطلبات لمتابعتها حتى التسليم.',
      emoji: '🎮',
      color: Color(0xFFF59E0B),
      inputLabel: 'معرّف اللاعب (ID)',
      inputHint: 'مثال: 5123456789',
      inputHelper: 'انسخ المعرّف من ملفك الشخصي داخل اللعبة.',
      options: [
        ProductOption(id: 'uc60', label: '60 شدة', price: 4.5),
        ProductOption(id: 'uc325', label: '325 شدة', price: 22),
        ProductOption(id: 'uc660', label: '660 شدة', price: 44),
        ProductOption(id: 'uc1800', label: '1800 شدة', price: 115),
      ],
      isFeatured: true,
      deliveryMinutes: 5,
      sold: 1240,
    ),
    Product(
      id: 'freefire',
      name: 'شحن فري فاير',
      category: ProductCategory.gameTopUp,
      tagline: 'جواهر فري فاير فوراً',
      description:
          'اختر عدد الجواهر التي تحتاجها لفري فاير وأدخل معرّف اللاعب. تتم مراجعة الطلب وتنفيذه خلال دقائق، مع إشعارات مستمرة لحالة الطلب.',
      emoji: '🔥',
      color: Color(0xFFEF4444),
      inputLabel: 'معرّف اللاعب (ID)',
      inputHint: 'مثال: 1234567890',
      inputHelper: 'يظهر المعرّف في صفحة الملف الشخصي داخل اللعبة.',
      options: [
        ProductOption(id: 'd100', label: '100 جوهرة', price: 5),
        ProductOption(id: 'd310', label: '310 جوهرة', price: 14),
        ProductOption(id: 'd520', label: '520 جوهرة', price: 23),
        ProductOption(id: 'd1080', label: '1080 جوهرة', price: 46),
      ],
      isFeatured: true,
      deliveryMinutes: 5,
      sold: 980,
    ),
    Product(
      id: 'fc-mobile',
      name: 'شحن FC Mobile',
      category: ProductCategory.gameTopUp,
      tagline: 'نقاط EA FC Mobile',
      description:
          'عزّز فريقك في FC Mobile بنقاط إضافية. أرسل معرّف اللاعب الصحيح وسنتولى الباقي مع تحديث مباشر لحالة الطلب.',
      emoji: '⚽',
      color: Color(0xFF16A34A),
      inputLabel: 'معرّف اللاعب (ID)',
      inputHint: 'مثال: 987654321',
      inputHelper: 'تأكد من المعرّف الظاهر في إعدادات الحساب.',
      options: [
        ProductOption(id: 'fc100', label: '100 نقطة', price: 5),
        ProductOption(id: 'fc250', label: '250 نقطة', price: 12),
        ProductOption(id: 'fc500', label: '500 نقطة', price: 23),
      ],
      deliveryMinutes: 8,
      sold: 610,
    ),
    Product(
      id: 'roblox',
      name: 'شحن روبلوكس',
      category: ProductCategory.gameTopUp,
      tagline: 'روبكس لحسابك مباشرة',
      description:
          'اشحن روبكس لحساب Roblox عبر اسم المستخدم. نراجع الاسم قبل الشحن لضمان وصول الرصيد إلى الحساب الصحيح.',
      emoji: '🧱',
      color: Color(0xFF64748B),
      inputLabel: 'اسم المستخدم في Roblox',
      inputHint: 'مثال: Sara_Playz',
      inputHelper: 'أدخل اسم المستخدم كما هو دون مسافات.',
      options: [
        ProductOption(id: 'r400', label: '400 روبكس', price: 19),
        ProductOption(id: 'r800', label: '800 روبكس', price: 38),
        ProductOption(id: 'r1700', label: '1700 روبكس', price: 79),
      ],
      deliveryMinutes: 10,
      sold: 420,
    ),
    Product(
      id: 'genshin',
      name: 'شحن جينشين إمباكت',
      category: ProductCategory.gameTopUp,
      tagline: 'كريستالات إبداعية',
      description:
          'اشحن الكريستالات الإبداعية لحساب جينشين إمباكت. أدخل معرّف اللاعب الموجود في أسفل شاشة الدخول ثم اختر الفئة المناسبة.',
      emoji: '✨',
      color: Color(0xFF6366F1),
      inputLabel: 'معرّف اللاعب (UID)',
      inputHint: 'مثال: 812345678',
      inputHelper: 'يظهر المعرّف أسفل شاشة الدخول إلى اللعبة.',
      options: [
        ProductOption(id: 'g60', label: '60 كريستالة', price: 5),
        ProductOption(id: 'g330', label: '330 كريستالة', price: 25),
        ProductOption(id: 'g1090', label: '1090 كريستالة', price: 79),
      ],
      deliveryMinutes: 10,
      sold: 320,
    ),
    Product(
      id: 'psn',
      name: 'بطاقة بلايستيشن',
      category: ProductCategory.giftCards,
      tagline: 'رصيد متجر PlayStation',
      description:
          'بطاقة رقمية لشحن محفظة حسابك في PlayStation Store. يصلك رمز البطاقة على بريدك الإلكتروني بعد تأكيد الطلب.',
      emoji: '🕹️',
      color: Color(0xFF2563EB),
      inputLabel: 'البريد الإلكتروني',
      inputHint: 'name@example.com',
      inputHelper: 'سيُرسل رمز البطاقة إلى هذا البريد.',
      options: [
        ProductOption(id: 'psn10', label: '10 دولار', price: 39),
        ProductOption(id: 'psn25', label: '25 دولار', price: 96),
        ProductOption(id: 'psn50', label: '50 دولار', price: 188),
        ProductOption(id: 'psn100', label: '100 دولار', price: 365),
      ],
      isFeatured: true,
      deliveryMinutes: 4,
      sold: 860,
    ),
    Product(
      id: 'xbox',
      name: 'بطاقة إكس بوكس',
      category: ProductCategory.giftCards,
      tagline: 'رصيد متجر Xbox',
      description:
          'اربح رصيداً لشراء الألعاب والإضافات من متجر Xbox. رمز رقمي أصلي يصل إلى بريدك الإلكتروني.',
      emoji: '🎯',
      color: Color(0xFF15803D),
      inputLabel: 'البريد الإلكتروني',
      inputHint: 'name@example.com',
      inputHelper: 'سيُرسل رمز البطاقة إلى هذا البريد.',
      options: [
        ProductOption(id: 'xbox10', label: '10 دولار', price: 39),
        ProductOption(id: 'xbox25', label: '25 دولار', price: 95),
        ProductOption(id: 'xbox50', label: '50 دولار', price: 185),
      ],
      deliveryMinutes: 4,
      sold: 540,
    ),
    Product(
      id: 'google-play',
      name: 'بطاقة جوجل بلاي',
      category: ProductCategory.giftCards,
      tagline: 'رصيد Google Play',
      description:
          'بطاقة جوجل بلاي الرقمية لشراء التطبيقات والألعاب والاشتراكات. يتم إرسال الرمز إلى بريدك الإلكتروني بعد المراجعة.',
      emoji: '🛍️',
      color: Color(0xFF0D9488),
      inputLabel: 'البريد الإلكتروني',
      inputHint: 'name@example.com',
      inputHelper: 'سيُرسل رمز البطاقة إلى هذا البريد.',
      options: [
        ProductOption(id: 'gp10', label: '10 دولار', price: 40),
        ProductOption(id: 'gp25', label: '25 دولار', price: 98),
        ProductOption(id: 'gp50', label: '50 دولار', price: 192),
      ],
      deliveryMinutes: 4,
      sold: 730,
    ),
    Product(
      id: 'itunes',
      name: 'بطاقة آيتونز',
      category: ProductCategory.giftCards,
      tagline: 'رصيد App Store و iTunes',
      description:
          'بطاقة آيتونز الرقمية المناسبة للتطبيقات والألعاب والاشتراكات على أجهزة آبل. رمز أصلي يصلك عبر البريد الإلكتروني.',
      emoji: '🎵',
      color: Color(0xFFDB2777),
      inputLabel: 'البريد الإلكتروني',
      inputHint: 'name@example.com',
      inputHelper: 'سيُرسل رمز البطاقة إلى هذا البريد.',
      options: [
        ProductOption(id: 'it10', label: '10 دولار', price: 41),
        ProductOption(id: 'it25', label: '25 دولار', price: 100),
        ProductOption(id: 'it50', label: '50 دولار', price: 196),
      ],
      deliveryMinutes: 4,
      sold: 410,
    ),
    Product(
      id: 'netflix',
      name: 'اشتراك نتفليكس',
      category: ProductCategory.subscriptions,
      tagline: 'أفلام ومسلسلات بلا حدود',
      description:
          'اشتراك نتفليكس الرقمي للاستمتاع بالمحتوى الترفيهي. نرسل بيانات التفعيل إلى بريدك الإلكتروني بعد تأكيد الطلب.',
      emoji: '🎬',
      color: Color(0xFFDC2626),
      inputLabel: 'البريد الإلكتروني',
      inputHint: 'name@example.com',
      inputHelper: 'ستصلك بيانات الاشتراك على هذا البريد.',
      options: [
        ProductOption(id: 'nf1', label: 'شهر واحد', price: 39),
        ProductOption(id: 'nf2', label: 'شهران', price: 75),
        ProductOption(id: 'nf3', label: '3 أشهر', price: 108),
      ],
      isFeatured: true,
      deliveryMinutes: 15,
      sold: 450,
    ),
    Product(
      id: 'spotify',
      name: 'اشتراك سبوتيفاي',
      category: ProductCategory.subscriptions,
      tagline: 'موسيقاك المفضلة دائماً',
      description:
          'اشتراك سبوتيفاي بريميوم للاستماع دون إعلانات. اختر المدة المناسبة وأدخل بريدك الإلكتروني لاستلام بيانات التفعيل.',
      emoji: '🎧',
      color: Color(0xFF1DB954),
      inputLabel: 'البريد الإلكتروني',
      inputHint: 'name@example.com',
      inputHelper: 'ستصلك بيانات الاشتراك على هذا البريد.',
      options: [
        ProductOption(id: 'sp1', label: 'شهر واحد', price: 23),
        ProductOption(id: 'sp3', label: '3 أشهر', price: 62),
        ProductOption(id: 'sp6', label: '6 أشهر', price: 115),
      ],
      deliveryMinutes: 15,
      sold: 390,
    ),
    Product(
      id: 'shahid',
      name: 'اشتراك شاهد',
      category: ProductCategory.subscriptions,
      tagline: 'أعمال عربية ورمضانية',
      description:
          'اشتراك شاهد VIP لمتابعة المسلسلات والأفلام والبرامج. تُرسل بيانات التفعيل إلى بريدك الإلكتروني بعد المراجعة.',
      emoji: '📺',
      color: Color(0xFF7C3AED),
      inputLabel: 'البريد الإلكتروني',
      inputHint: 'name@example.com',
      inputHelper: 'ستصلك بيانات الاشتراك على هذا البريد.',
      options: [
        ProductOption(id: 'sh1', label: 'شهر واحد', price: 29),
        ProductOption(id: 'sh3', label: '3 أشهر', price: 78),
        ProductOption(id: 'sh6', label: '6 أشهر', price: 148),
      ],
      deliveryMinutes: 15,
      sold: 280,
    ),
  ];
}

CartItem _item(
  List<Product> products,
  String productId,
  String optionId,
  int quantity,
  String input,
) {
  final product = products.firstWhere((item) => item.id == productId);
  final option = product.options.firstWhere((item) => item.id == optionId);
  return CartItem(
    product: product,
    option: option,
    quantity: quantity,
    customerInput: input,
  );
}

Order _order({
  required String id,
  required List<CartItem> items,
  required String customerName,
  required String contact,
  required String paymentMethod,
  required DateTime createdAt,
  required OrderStatus status,
  required DateTime statusAt,
  String note = '',
}) {
  final total = items.fold<double>(0, (sum, item) => sum + item.total);
  final events = <OrderEvent>[
    OrderEvent(
      status: OrderStatus.pending,
      at: createdAt,
      note: 'تم استلام الطلب وهو بانتظار المراجعة',
    ),
  ];
  if (status == OrderStatus.processing) {
    events.add(
      OrderEvent(
        status: OrderStatus.processing,
        at: statusAt,
        note: 'تم تأكيد الدفع وبدأ تنفيذ الطلب',
      ),
    );
  } else if (status == OrderStatus.completed) {
    events.add(
      OrderEvent(
        status: OrderStatus.processing,
        at: createdAt.add(const Duration(minutes: 6)),
        note: 'تم تأكيد الدفع وبدأ تنفيذ الطلب',
      ),
    );
    events.add(
      OrderEvent(
        status: OrderStatus.completed,
        at: statusAt,
        note: 'تم تسليم المنتج وإكمال الطلب',
      ),
    );
  } else if (status == OrderStatus.cancelled) {
    events.add(
      OrderEvent(
        status: OrderStatus.cancelled,
        at: statusAt,
        note: 'تم إلغاء الطلب بناءً على طلب العميل',
      ),
    );
  }
  return Order(
    id: id,
    items: items,
    customerName: customerName,
    contact: contact,
    paymentMethod: paymentMethod,
    total: total,
    createdAt: createdAt,
    status: status,
    events: events,
    note: note,
  );
}

List<Order> buildSeedOrders(List<Product> products) {
  final now = DateTime.now();
  return [
    _order(
      id: 'ORD-1048',
      items: [
        _item(products, 'pubg', 'uc325', 1, '5123456789'),
        _item(products, 'google-play', 'gp10', 1, 'sara.q@example.com'),
      ],
      customerName: 'سارة القحطاني',
      contact: '0555123456',
      paymentMethod: 'Apple Pay',
      createdAt: now.subtract(const Duration(minutes: 25)),
      status: OrderStatus.pending,
      statusAt: now.subtract(const Duration(minutes: 25)),
    ),
    _order(
      id: 'ORD-1047',
      items: [
        _item(products, 'netflix', 'nf1', 1, 'sara.q@example.com'),
        _item(products, 'spotify', 'sp3', 1, 'sara.q@example.com'),
      ],
      customerName: 'سارة القحطاني',
      contact: '0555123456',
      paymentMethod: 'STC Pay',
      createdAt: now.subtract(const Duration(hours: 5)),
      status: OrderStatus.processing,
      statusAt: now.subtract(const Duration(hours: 4, minutes: 48)),
      note: 'الرجاء التفعيل على نفس البريد.',
    ),
    _order(
      id: 'ORD-1046',
      items: [
        _item(products, 'itunes', 'it25', 1, 'khaled.h@example.com'),
      ],
      customerName: 'خالد الحربي',
      contact: '0555987654',
      paymentMethod: 'Apple Pay',
      createdAt: now.subtract(const Duration(hours: 8)),
      status: OrderStatus.pending,
      statusAt: now.subtract(const Duration(hours: 8)),
    ),
    _order(
      id: 'ORD-1045',
      items: [
        _item(products, 'shahid', 'sh3', 1, 'noura.a@example.com'),
        _item(products, 'google-play', 'gp25', 1, 'noura.a@example.com'),
      ],
      customerName: 'نورة العلي',
      contact: '0555443322',
      paymentMethod: 'مدى',
      createdAt: now.subtract(const Duration(days: 2, hours: 3)),
      status: OrderStatus.completed,
      statusAt: now.subtract(const Duration(days: 2, hours: 2, minutes: 20)),
    ),
    _order(
      id: 'ORD-1044',
      items: [
        _item(products, 'freefire', 'd520', 1, '5123456780'),
        _item(products, 'psn', 'psn25', 1, 'sara.q@example.com'),
      ],
      customerName: 'سارة القحطاني',
      contact: '0555123456',
      paymentMethod: 'STC Pay',
      createdAt: now.subtract(const Duration(days: 4, hours: 2)),
      status: OrderStatus.completed,
      statusAt: now.subtract(const Duration(days: 4, hours: 1, minutes: 40)),
    ),
    _order(
      id: 'ORD-1043',
      items: [
        _item(products, 'roblox', 'r800', 1, 'Sara_Playz'),
      ],
      customerName: 'سارة القحطاني',
      contact: '0555123456',
      paymentMethod: 'مدى',
      createdAt: now.subtract(const Duration(days: 7, hours: 1)),
      status: OrderStatus.cancelled,
      statusAt: now.subtract(const Duration(days: 7, minutes: 30)),
    ),
    _order(
      id: 'ORD-1042',
      items: [
        _item(products, 'psn', 'psn25', 1, 'khaled.h@example.com'),
        _item(products, 'xbox', 'xbox10', 1, 'khaled.h@example.com'),
      ],
      customerName: 'خالد الحربي',
      contact: '0555987654',
      paymentMethod: 'تحويل بنكي',
      createdAt: now.subtract(const Duration(days: 9)),
      status: OrderStatus.completed,
      statusAt: now.subtract(const Duration(days: 8, hours: 23, minutes: 35)),
    ),
  ];
}
