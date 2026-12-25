import 'dart:async';

import 'package:flutter/foundation.dart';

import 'data/seed_data.dart';
import 'models.dart';
import 'services/telegram_service.dart';
import 'utils.dart';

class StoreState extends ChangeNotifier {
  StoreState({TelegramService? telegram})
      : _telegram = telegram ?? TelegramService() {
    _seed();
    _loadingTimer = Timer(const Duration(milliseconds: 450), () {
      if (_disposed) {
        return;
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  static const String currentUserName = 'سارة القحطاني';
  static const String currentUserPhone = '0555123456';

  static final RegExp _tokenPattern = RegExp(r'^\d+:[A-Za-z0-9_-]{20,}$');
  static final RegExp _chatPattern = RegExp(r'^(-?\d+|@[A-Za-z0-9_]{4,})$');
  static final RegExp _numericChatPattern = RegExp(r'^-?\d+$');

  static const String _adminHelpText = '🤖 أوامر بوت الإدارة\n'
      '/stats: ملخص الطلبات والإيرادات\n'
      '/orders [الحالة]: أحدث الطلبات\n'
      '/order ORD-1048: تفاصيل طلب\n'
      '/processing ORD-1048: نقل الطلب إلى قيد التنفيذ\n'
      '/complete ORD-1048: إكمال الطلب\n'
      '/cancel ORD-1048: إلغاء الطلب\n'
      '/products: حالة المنتجات وأسعارها\n'
      '/pause pubg: إيقاف منتج مؤقتاً\n'
      '/activate pubg: إعادة تفعيل منتج\n'
      '/help: عرض هذه القائمة';

  final TelegramService _telegram;

  late List<Product> _products;
  late List<Order> _orders;
  final List<CartItem> _cart = [];
  final List<BotMessage> _botMessages = [];

  Timer? _loadingTimer;
  Timer? _adminPollTimer;
  bool _disposed = false;
  bool _isLoading = true;
  int _tabIndex = 0;
  int _nextOrderNumber = 1049;
  int _nextMessageId = 1;
  int _adminPollOffset = 0;
  int _adminGeneration = 0;
  bool _pollInFlight = false;
  String? _lastPollError;

  String _orderBotToken = '';
  String _orderBotChatId = '';
  String _orderBotUsername = '';
  String _orderBotChatTitle = '';
  bool _orderBotConnected = false;
  bool _orderBotBusy = false;
  String? _orderBotError;

  String _adminBotToken = '';
  String _adminBotChatId = '';
  String _adminBotUsername = '';
  String _adminBotChatTitle = '';
  bool _adminBotConnected = false;
  bool _adminBotBusy = false;
  String? _adminBotError;

  void _seed() {
    _products = List<Product>.of(buildSeedProducts());
    _orders = buildSeedOrders(_products);
    final sample = _orders.firstWhere(
      (order) => order.id == 'ORD-1048',
      orElse: () => _orders.first,
    );
    _appendMessage(
      BotKind.orders,
      BotDirection.system,
      'بوت الطلبات جاهز في وضع المحاكاة. يرسل إشعارات الطلبات الجديدة وتحديثات حالتها فقط.',
      at: sample.createdAt.subtract(const Duration(minutes: 6)),
    );
    _appendMessage(
      BotKind.orders,
      BotDirection.outgoing,
      _orderBotMessage(sample),
      at: sample.createdAt,
    );
    _appendMessage(
      BotKind.admin,
      BotDirection.system,
      'بوت لوحة التحكم جاهز في وضع المحاكاة. اكتب /help لعرض الأوامر المتاحة.',
      at: sample.createdAt.subtract(const Duration(minutes: 4)),
    );
    _appendMessage(
      BotKind.admin,
      BotDirection.outgoing,
      _adminNewOrderMessage(sample),
      at: sample.createdAt,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _loadingTimer?.cancel();
    _stopAdminPolling();
    _telegram.close();
    super.dispose();
  }

  bool get isLoading => _isLoading;
  int get tabIndex => _tabIndex;
  List<Product> get products => List.unmodifiable(_products);
  List<Product> get activeProducts =>
      _products.where((product) => product.isActive).toList(growable: false);
  int get activeProductsCount =>
      _products.where((product) => product.isActive).length;
  List<CartItem> get cart => List.unmodifiable(_cart);
  List<Order> get orders => List.unmodifiable(_orders);
  List<Order> get myOrders => _orders
      .where((order) => order.contact == currentUserPhone)
      .toList(growable: false);
  List<BotMessage> get botMessages => List.unmodifiable(_botMessages);

  List<BotMessage> messagesFor(BotKind bot) =>
      _botMessages.where((message) => message.bot == bot).toList(growable: false);

  int get cartCount =>
      _cart.fold(0, (sum, item) => sum + item.quantity);

  double get cartTotal =>
      _cart.fold(0.0, (sum, item) => sum + item.total);

  int countByStatus(OrderStatus status) =>
      _orders.where((order) => order.status == status).length;

  double get completedRevenue => _orders
      .where((order) => order.status == OrderStatus.completed)
      .fold(0.0, (sum, order) => sum + order.total);

  double get averageOrderValue => _orders.isEmpty
      ? 0
      : _orders.fold<double>(0, (sum, order) => sum + order.total) /
          _orders.length;

  double get myCompletedSpent => myOrders
      .where((order) => order.status == OrderStatus.completed)
      .fold(0.0, (sum, order) => sum + order.total);

  int get myCompletedCount =>
      myOrders.where((order) => order.status == OrderStatus.completed).length;

  Product? findProduct(String id) {
    for (final product in _products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }

  String get orderBotToken => _orderBotToken;
  String get orderBotChatId => _orderBotChatId;
  String get orderBotUsername => _orderBotUsername;
  String get orderBotChatTitle => _orderBotChatTitle;
  bool get orderBotConnected => _orderBotConnected;
  bool get orderBotBusy => _orderBotBusy;
  String? get orderBotError => _orderBotError;

  String get adminBotToken => _adminBotToken;
  String get adminBotChatId => _adminBotChatId;
  String get adminBotUsername => _adminBotUsername;
  String get adminBotChatTitle => _adminBotChatTitle;
  bool get adminBotConnected => _adminBotConnected;
  bool get adminBotBusy => _adminBotBusy;
  String? get adminBotError => _adminBotError;

  void selectTab(int index) {
    if (index == _tabIndex || index < 0 || index > 3) {
      return;
    }
    _tabIndex = index;
    notifyListeners();
  }

  void reloadStore() {
    if (_isLoading) {
      return;
    }
    _isLoading = true;
    notifyListeners();
    _loadingTimer?.cancel();
    _loadingTimer = Timer(const Duration(milliseconds: 450), () {
      if (_disposed) {
        return;
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  void addToCart({
    required Product product,
    required ProductOption option,
    required int quantity,
    required String customerInput,
  }) {
    final item = CartItem(
      product: product,
      option: option,
      quantity: quantity.clamp(1, 10),
      customerInput: customerInput.trim(),
    );
    final index = _cart.indexWhere((entry) => entry.key == item.key);
    if (index >= 0) {
      final nextQuantity = (_cart[index].quantity + item.quantity).clamp(1, 10);
      _cart[index] = _cart[index].copyWith(quantity: nextQuantity);
    } else {
      _cart.add(item);
    }
    notifyListeners();
  }

  void updateCartQuantity(String key, int quantity) {
    final index = _cart.indexWhere((item) => item.key == key);
    if (index < 0) {
      return;
    }
    _cart[index] =
        _cart[index].copyWith(quantity: quantity.clamp(1, 10));
    notifyListeners();
  }

  void removeFromCart(String key) {
    _cart.removeWhere((item) => item.key == key);
    notifyListeners();
  }

  void clearCart() {
    if (_cart.isEmpty) {
      return;
    }
    _cart.clear();
    notifyListeners();
  }

  Future<Order> placeOrder({
    required String name,
    required String phone,
    required String paymentMethod,
    String note = '',
  }) async {
    if (_cart.isEmpty) {
      throw StateError('Cart is empty');
    }
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (_disposed) {
      throw StateError('Store state was disposed');
    }
    final now = DateTime.now();
    final order = Order(
      id: 'ORD-${_nextOrderNumber++}',
      items: List<CartItem>.of(_cart),
      customerName: name.trim(),
      contact: phone.trim(),
      paymentMethod: paymentMethod,
      total: cartTotal,
      createdAt: now,
      status: OrderStatus.pending,
      note: note.trim(),
      events: [
        OrderEvent(
          status: OrderStatus.pending,
          at: now,
          note: 'تم استلام الطلب وهو بانتظار المراجعة',
        ),
      ],
    );
    _orders.insert(0, order);
    _cart.clear();
    _announceNewOrder(order);
    return order;
  }

  void changeOrderStatus(
    String orderId,
    OrderStatus status, {
    String? note,
  }) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index < 0) {
      return;
    }
    final current = _orders[index];
    if (current.status == status) {
      return;
    }
    final now = DateTime.now();
    final updated = current.copyWith(
      status: status,
      events: [
        ...current.events,
        OrderEvent(
          status: status,
          at: now,
          note: note ?? _defaultStatusNote(status),
        ),
      ],
    );
    _orders[index] = updated;
    final message = _orderStatusMessage(updated);
    _appendMessage(BotKind.orders, BotDirection.outgoing, message);
    notifyListeners();
    unawaited(_deliver(BotKind.orders, message));
  }

  void toggleProductActive(String productId, bool isActive) {
    final index = _products.indexWhere((product) => product.id == productId);
    if (index < 0) {
      return;
    }
    _products[index] = _products[index].copyWith(isActive: isActive);
    notifyListeners();
  }

  void updateProductPrices(String productId, Map<String, double> prices) {
    final index = _products.indexWhere((product) => product.id == productId);
    if (index < 0) {
      return;
    }
    final product = _products[index];
    final updatedOptions = product.options.map((option) {
      final price = prices[option.id];
      return price == null ? option : option.copyWith(price: price);
    }).toList(growable: false);
    _products[index] = product.copyWith(options: updatedOptions);
    notifyListeners();
  }

  void clearBotError(BotKind kind) {
    final hasError = kind == BotKind.orders
        ? _orderBotError != null
        : _adminBotError != null;
    if (!hasError) {
      return;
    }
    _setBotError(kind, null);
    notifyListeners();
  }

  Future<bool> connectOrderBot({
    required String token,
    required String chatId,
  }) {
    return _connectBot(BotKind.orders, token: token, chatId: chatId);
  }

  Future<bool> connectAdminBot({
    required String token,
    required String chatId,
  }) {
    return _connectBot(BotKind.admin, token: token, chatId: chatId);
  }

  void disconnectBot(BotKind kind) {
    if (kind == BotKind.orders) {
      _orderBotToken = '';
      _orderBotChatId = '';
      _orderBotUsername = '';
      _orderBotChatTitle = '';
      _orderBotConnected = false;
      _orderBotBusy = false;
      _orderBotError = null;
    } else {
      _stopAdminPolling();
      _adminBotToken = '';
      _adminBotChatId = '';
      _adminBotUsername = '';
      _adminBotChatTitle = '';
      _adminBotConnected = false;
      _adminBotBusy = false;
      _adminBotError = null;
      _adminPollOffset = 0;
      _lastPollError = null;
    }
    final label =
        kind == BotKind.orders ? 'بوت الطلبات' : 'بوت لوحة التحكم';
    _appendMessage(
      kind,
      BotDirection.system,
      'تم فصل $label والعودة إلى وضع المحاكاة داخل التطبيق.',
    );
    notifyListeners();
  }

  Future<void> runAdminCommand(String raw) async {
    final text = raw.trim();
    if (text.isEmpty) {
      return;
    }
    _appendMessage(BotKind.admin, BotDirection.incoming, text);
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (_disposed) {
      return;
    }
    final reply = _handleAdminCommand(text);
    _appendMessage(BotKind.admin, BotDirection.outgoing, reply);
    notifyListeners();
  }

  Future<bool> _connectBot(
    BotKind kind, {
    required String token,
    required String chatId,
  }) async {
    final cleanToken = token.trim();
    final cleanChat = chatId.trim();
    _setBotBusy(kind, true);
    _setBotError(kind, null);
    notifyListeners();

    String? validation;
    if (cleanToken.isEmpty || cleanChat.isEmpty) {
      validation = 'أدخل رمز البوت ومعرّف المحادثة لإكمال الربط.';
    } else if (!_tokenPattern.hasMatch(cleanToken)) {
      validation = 'رمز البوت غير صالح. انسخه كما هو من BotFather.';
    } else if (!_chatPattern.hasMatch(cleanChat)) {
      validation =
          'معرّف المحادثة غير صالح. استخدم المعرّف الرقمي أو اسم قناة يبدأ بـ @.';
    } else if (kind == BotKind.admin && !_numericChatPattern.hasMatch(cleanChat)) {
      validation =
          'معرّف محادثة الإدارة يجب أن يكون رقمياً. أرسل رسالة للبوت ثم استخدم معرّف محادثتك.';
    }
    if (validation != null) {
      _setBotError(kind, validation);
      _setBotBusy(kind, false);
      notifyListeners();
      return false;
    }

    try {
      final info = await _telegram.getMe(cleanToken);
      final chat = await _telegram.getChat(
        token: cleanToken,
        chatId: cleanChat,
      );
      if (_disposed) {
        return false;
      }
      if (kind == BotKind.orders) {
        _orderBotToken = cleanToken;
        _orderBotChatId = cleanChat;
        _orderBotUsername = info.username;
        _orderBotChatTitle = chat.title;
        _orderBotConnected = true;
        _orderBotError = null;
      } else {
        _adminBotToken = cleanToken;
        _adminBotChatId = cleanChat;
        _adminBotUsername = info.username;
        _adminBotChatTitle = chat.title;
        _adminBotConnected = true;
        _adminBotError = null;
        _adminPollOffset = 0;
        _lastPollError = null;
        _startAdminPolling();
      }
      final label =
          kind == BotKind.orders ? 'بوت الطلبات' : 'بوت لوحة التحكم';
      final handle = info.username.isEmpty ? '' : ' مع @${info.username}';
      _appendMessage(
        kind,
        BotDirection.system,
        'تم ربط $label بنجاح$handle، والمحادثة «${chat.title}».',
      );
      _setBotBusy(kind, false);
      notifyListeners();
      return true;
    } on TelegramException catch (error) {
      if (_disposed) {
        return false;
      }
      _setBotError(kind, error.message);
      _setBotBusy(kind, false);
      notifyListeners();
      return false;
    } catch (_) {
      if (_disposed) {
        return false;
      }
      _setBotError(
        kind,
        'تعذر ربط البوت حالياً. تحقق من البيانات وحاول مرة أخرى.',
      );
      _setBotBusy(kind, false);
      notifyListeners();
      return false;
    }
  }

  void _startAdminPolling() {
    _adminPollTimer?.cancel();
    _adminGeneration++;
    _adminPollTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _pollAdminBot(),
    );
  }

  void _stopAdminPolling() {
    _adminPollTimer?.cancel();
    _adminPollTimer = null;
    _adminGeneration++;
  }

  Future<void> _pollAdminBot() async {
    if (_disposed || _pollInFlight || !_adminBotConnected) {
      return;
    }
    final generation = _adminGeneration;
    _pollInFlight = true;
    try {
      final updates = await _telegram.getUpdates(
        token: _adminBotToken,
        offset: _adminPollOffset,
      );
      if (_disposed ||
          generation != _adminGeneration ||
          !_adminBotConnected) {
        return;
      }
      for (final update in updates) {
        if (update.updateId >= _adminPollOffset) {
          _adminPollOffset = update.updateId + 1;
        }
        if ('${update.chatId}' != _adminBotChatId) {
          continue;
        }
        _appendMessage(BotKind.admin, BotDirection.incoming, update.text);
        final reply = _handleAdminCommand(update.text);
        _appendMessage(BotKind.admin, BotDirection.outgoing, reply);
        notifyListeners();
        try {
          await _telegram.sendMessage(
            token: _adminBotToken,
            chatId: _adminBotChatId,
            text: reply,
          );
        } on TelegramException catch (error) {
          if (_disposed || generation != _adminGeneration) {
            return;
          }
          _appendMessage(
            BotKind.admin,
            BotDirection.system,
            'تعذر إرسال رد البوت: ${error.message}',
          );
          notifyListeners();
        }
      }
      _lastPollError = null;
    } on TelegramException catch (error) {
      if (!_disposed &&
          generation == _adminGeneration &&
          _lastPollError != error.message) {
        _lastPollError = error.message;
        _appendMessage(
          BotKind.admin,
          BotDirection.system,
          'تعذر استقبال أوامر تيليجرام: ${error.message}',
        );
        notifyListeners();
      }
    } catch (_) {
      if (!_disposed &&
          generation == _adminGeneration &&
          _lastPollError != 'unexpected') {
        _lastPollError = 'unexpected';
        _appendMessage(
          BotKind.admin,
          BotDirection.system,
          'تعذر استقبال أوامر تيليجرام حالياً. سيتم إعادة المحاولة تلقائياً.',
        );
        notifyListeners();
      }
    } finally {
      _pollInFlight = false;
    }
  }

  void _setBotBusy(BotKind kind, bool value) {
    if (kind == BotKind.orders) {
      _orderBotBusy = value;
    } else {
      _adminBotBusy = value;
    }
  }

  void _setBotError(BotKind kind, String? value) {
    if (kind == BotKind.orders) {
      _orderBotError = value;
    } else {
      _adminBotError = value;
    }
  }

  void _announceNewOrder(Order order) {
    final orderMessage = _orderBotMessage(order);
    final adminMessage = _adminNewOrderMessage(order);
    _appendMessage(BotKind.orders, BotDirection.outgoing, orderMessage);
    _appendMessage(BotKind.admin, BotDirection.outgoing, adminMessage);
    notifyListeners();
    unawaited(_deliver(BotKind.orders, orderMessage));
    unawaited(_deliver(BotKind.admin, adminMessage));
  }

  Future<void> _deliver(BotKind kind, String text) async {
    final connected =
        kind == BotKind.orders ? _orderBotConnected : _adminBotConnected;
    if (!connected) {
      return;
    }
    final token = kind == BotKind.orders ? _orderBotToken : _adminBotToken;
    final chatId =
        kind == BotKind.orders ? _orderBotChatId : _adminBotChatId;
    try {
      await _telegram.sendMessage(token: token, chatId: chatId, text: text);
    } on TelegramException catch (error) {
      if (_disposed) {
        return;
      }
      _appendMessage(
        kind,
        BotDirection.system,
        'تعذر إرسال الرسالة إلى تيليجرام: ${error.message}',
      );
      notifyListeners();
    } catch (_) {
      if (_disposed) {
        return;
      }
      _appendMessage(
        kind,
        BotDirection.system,
        'تعذر إرسال الرسالة إلى تيليجرام. تحقق من الربط.',
      );
      notifyListeners();
    }
  }

  void _appendMessage(
    BotKind bot,
    BotDirection direction,
    String text, {
    DateTime? at,
  }) {
    _botMessages.add(
      BotMessage(
        id: _nextMessageId++,
        bot: bot,
        direction: direction,
        text: text,
        at: at ?? DateTime.now(),
      ),
    );
  }

  String _orderBotMessage(Order order) {
    final lines = <String>[
      '🛒 طلب جديد: ${order.id}',
      '👤 العميل: ${order.customerName}',
      '📱 التواصل: ${order.contact}',
      '💳 الدفع: ${order.paymentMethod}',
      '────────────',
    ];
    for (final item in order.items) {
      lines.add(
        '• ${item.product.name} - ${item.option.label} ×${item.quantity}',
      );
      lines.add('  ${item.product.inputLabel}: ${item.customerInput}');
    }
    lines.add('────────────');
    lines.add('💰 الإجمالي: ${formatPrice(order.total)}');
    if (order.note.trim().isNotEmpty) {
      lines.add('📝 ملاحظة: ${order.note.trim()}');
    }
    lines.add('🕒 ${formatDateTime(order.createdAt)}');
    return lines.join('\n');
  }

  String _orderStatusMessage(Order order) {
    final lastEvent = order.events.isEmpty ? null : order.events.last;
    return '${_statusEmoji(order.status)} تحديث الطلب ${order.id}\n'
        '📌 الحالة الجديدة: ${order.status.label}\n'
        '👤 العميل: ${order.customerName}\n'
        '💰 الإجمالي: ${formatPrice(order.total)}\n'
        '🕒 ${formatDateTime(lastEvent?.at ?? DateTime.now())}';
  }

  String _adminNewOrderMessage(Order order) {
    return '🔔 طلب جديد: ${order.id}\n'
        '👤 ${order.customerName}\n'
        '💰 ${formatPrice(order.total)}\n'
        '📦 عدد المنتجات: ${order.units}\n'
        '📌 ${order.status.label}\n'
        'استخدم /order ${order.id} لعرض التفاصيل.';
  }

  String _defaultStatusNote(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'أعيد فتح الطلب للمراجعة';
      case OrderStatus.processing:
        return 'تم تأكيد الدفع وبدأ تنفيذ الطلب';
      case OrderStatus.completed:
        return 'تم تسليم المنتج وإكمال الطلب';
      case OrderStatus.cancelled:
        return 'تم إلغاء الطلب';
    }
  }

  String _statusEmoji(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return '🕒';
      case OrderStatus.processing:
        return '⚙️';
      case OrderStatus.completed:
        return '✅';
      case OrderStatus.cancelled:
        return '🚫';
    }
  }

  String _statsText() {
    return '📊 إحصائيات المتجر\n'
        '• إجمالي الطلبات: ${_orders.length}\n'
        '• قيد المراجعة: ${countByStatus(OrderStatus.pending)}\n'
        '• قيد التنفيذ: ${countByStatus(OrderStatus.processing)}\n'
        '• مكتملة: ${countByStatus(OrderStatus.completed)}\n'
        '• ملغاة: ${countByStatus(OrderStatus.cancelled)}\n'
        '• إيرادات الطلبات المكتملة: ${formatPrice(completedRevenue)}\n'
        '• متوسط قيمة الطلب: ${formatPrice(averageOrderValue)}\n'
        '• منتجات متاحة: $activeProductsCount من ${_products.length}';
  }

  String _handleAdminCommand(String raw) {
    final text = raw.trim();
    if (text.isEmpty) {
      return 'أرسل أمراً مثل /stats. اكتب /help لعرض القائمة.';
    }
    if (!text.startsWith('/')) {
      return 'أرسل أمراً يبدأ بـ / مثل /stats أو /orders. اكتب /help لعرض جميع الأوامر.';
    }
    final parts = text.split(RegExp(r'\s+'));
    var command = parts.first.toLowerCase();
    final atIndex = command.indexOf('@');
    if (atIndex > 0) {
      command = command.substring(0, atIndex);
    }
    final args = parts.skip(1).toList(growable: false);
    switch (command) {
      case '/start':
      case '/help':
        return _adminHelpText;
      case '/stats':
        return _statsText();
      case '/orders':
        return _ordersCommand(args);
      case '/order':
        return _orderCommand(args);
      case '/processing':
      case '/process':
        return _statusCommand(args, OrderStatus.processing);
      case '/complete':
      case '/completed':
      case '/done':
        return _statusCommand(args, OrderStatus.completed);
      case '/cancel':
      case '/cancelled':
        return _statusCommand(args, OrderStatus.cancelled);
      case '/products':
        return _productsCommand();
      case '/pause':
        return _productActiveCommand(args, false);
      case '/activate':
        return _productActiveCommand(args, true);
      default:
        return 'أمر غير معروف. اكتب /help لعرض الأوامر المتاحة.';
    }
  }

  String _ordersCommand(List<String> args) {
    OrderStatus? status;
    if (args.isNotEmpty) {
      final key = args.first.toLowerCase();
      if (const ['pending', 'المراجعة', 'مراجعة'].contains(key)) {
        status = OrderStatus.pending;
      } else if (const ['processing', 'التنفيذ', 'تنفيذ'].contains(key)) {
        status = OrderStatus.processing;
      } else if (const ['completed', 'complete', 'مكتمل', 'مكتملة']
          .contains(key)) {
        status = OrderStatus.completed;
      } else if (const [
        'cancelled',
        'canceled',
        'cancel',
        'ملغي',
        'ملغاة',
        'ملغى',
      ].contains(key)) {
        status = OrderStatus.cancelled;
      } else {
        return 'حالة غير معروفة. استخدم: pending أو processing أو completed أو cancelled.';
      }
    }
    final list = status == null
        ? _orders
        : _orders.where((order) => order.status == status).toList();
    if (list.isEmpty) {
      return status == null
          ? 'لا توجد طلبات حتى الآن.'
          : 'لا توجد طلبات بحالة «${status.label}» حالياً.';
    }
    final buffer = StringBuffer('🧾 أحدث الطلبات (${list.length})\n');
    for (final order in list.take(8)) {
      buffer.writeln(
        '${_statusEmoji(order.status)} ${order.id} • ${order.customerName} • ${formatPrice(order.total)} • ${order.status.label}',
      );
    }
    if (list.length > 8) {
      buffer.writeln('وهناك ${list.length - 8} طلباً آخر.');
    }
    return buffer.toString().trimRight();
  }

  String _orderCommand(List<String> args) {
    if (args.isEmpty) {
      return 'أرسل رقم الطلب بعد الأمر. مثال: /order ORD-1048';
    }
    final order = _findOrderByArg(args.first);
    if (order == null) {
      return 'لم أجد الطلب ${args.first}. استخدم /orders لعرض أرقام الطلبات.';
    }
    final buffer = StringBuffer('🧾 الطلب ${order.id}\n')
      ..writeln('👤 العميل: ${order.customerName}')
      ..writeln('📱 التواصل: ${order.contact}')
      ..writeln('💳 الدفع: ${order.paymentMethod}')
      ..writeln('📌 الحالة: ${order.status.label}')
      ..writeln('🕒 التاريخ: ${formatDateTime(order.createdAt)}')
      ..writeln('المنتجات:');
    for (final item in order.items) {
      buffer.writeln(
        '• ${item.product.name} - ${item.option.label} ×${item.quantity}',
      );
      buffer.writeln('  ${item.product.inputLabel}: ${item.customerInput}');
    }
    buffer.writeln('💰 الإجمالي: ${formatPrice(order.total)}');
    if (order.note.trim().isNotEmpty) {
      buffer.write('📝 ملاحظة: ${order.note.trim()}');
    }
    return buffer.toString().trimRight();
  }

  String _statusCommand(List<String> args, OrderStatus target) {
    if (args.isEmpty) {
      return 'أرسل رقم الطلب بعد الأمر. مثال: /complete ORD-1048';
    }
    final order = _findOrderByArg(args.first);
    if (order == null) {
      return 'لم أجد الطلب ${args.first}. استخدم /orders لعرض أرقام الطلبات.';
    }
    if (order.status == target) {
      return 'الطلب ${order.id} حالته الحالية «${target.label}» بالفعل.';
    }
    changeOrderStatus(order.id, target);
    return '${_statusEmoji(target)} تم تحديث حالة الطلب ${order.id} إلى «${target.label}».';
  }

  String _productsCommand() {
    final buffer = StringBuffer('🎮 المنتجات (${_products.length})\n');
    for (final product in _products) {
      buffer.writeln(
        '• ${product.id}: ${product.name} • ${product.isActive ? 'متاح' : 'متوقف'} • يبدأ من ${formatPrice(product.minPrice)}',
      );
    }
    buffer.write('استخدم /pause أو /activate مع معرّف المنتج للتحكم به.');
    return buffer.toString();
  }

  String _productActiveCommand(List<String> args, bool active) {
    if (args.isEmpty) {
      return 'أرسل معرّف المنتج بعد الأمر. مثال: /pause pubg';
    }
    final id = args.first.toLowerCase();
    final index = _products.indexWhere((product) => product.id == id);
    if (index < 0) {
      return 'لم أجد منتجاً بالمعرّف «$id». استخدم /products لعرض المعرّفات.';
    }
    final product = _products[index];
    if (product.isActive == active) {
      return 'المنتج «${product.name}» ${active ? 'متاح بالفعل' : 'متوقف بالفعل'}.';
    }
    _products[index] = product.copyWith(isActive: active);
    notifyListeners();
    return active
        ? '▶️ تم إعادة تفعيل المنتج «${product.name}».'
        : '⏸️ تم إيقاف المنتج «${product.name}» مؤقتاً ولن يظهر للعملاء.';
  }

  Order? _findOrderByArg(String raw) {
    var value = raw.trim().toUpperCase();
    if (value.startsWith('#')) {
      value = value.substring(1);
    }
    if (RegExp(r'^\d+$').hasMatch(value)) {
      value = 'ORD-$value';
    }
    for (final order in _orders) {
      if (order.id == value) {
        return order;
      }
    }
    return null;
  }
}
