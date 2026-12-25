import 'dart:async';
import 'dart:convert';
import 'dart:io';

class TelegramException implements Exception {
  const TelegramException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TelegramBotInfo {
  const TelegramBotInfo({
    required this.id,
    required this.username,
    required this.firstName,
  });

  final int id;
  final String username;
  final String firstName;
}

class TelegramChatInfo {
  const TelegramChatInfo({required this.id, required this.title});

  final int id;
  final String title;
}

class TelegramUpdate {
  const TelegramUpdate({
    required this.updateId,
    required this.chatId,
    required this.text,
    required this.senderName,
  });

  final int updateId;
  final int chatId;
  final String text;
  final String senderName;
}

class TelegramService {
  TelegramService({HttpClient? client}) : _client = client;

  HttpClient? _client;

  static const Duration _requestTimeout = Duration(seconds: 15);

  HttpClient get _httpClient {
    final existing = _client;
    if (existing != null) {
      return existing;
    }
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    _client = client;
    return client;
  }

  Uri _uri(String token, String method, [Map<String, String>? query]) {
    return Uri.https(
      'api.telegram.org',
      '/bot$token/$method',
      query == null || query.isEmpty ? null : query,
    );
  }

  Future<Map<String, dynamic>> _request(
    String token,
    String method, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    try {
      final uri = _uri(token, method, query);
      final client = _httpClient;
      final HttpClientRequest request;
      if (body == null) {
        request = await client.getUrl(uri).timeout(_requestTimeout);
      } else {
        request = await client.postUrl(uri).timeout(_requestTimeout);
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }
      final response = await request.close().timeout(_requestTimeout);
      final raw =
          await response.transform(utf8.decoder).join().timeout(_requestTimeout);
      Map<String, dynamic> data;
      try {
        data = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        throw const TelegramException(
          'تعذر قراءة رد تيليجرام. حاول مرة أخرى.',
        );
      }
      if (response.statusCode != 200 || data['ok'] != true) {
        throw TelegramException(_friendlyError(response.statusCode, data));
      }
      final result = data['result'];
      if (result is Map<String, dynamic>) {
        return result;
      }
      return <String, dynamic>{'value': result};
    } on TelegramException {
      rethrow;
    } on TimeoutException {
      throw const TelegramException(
        'انتهت مهلة الاتصال بتيليجرام. تحقق من اتصالك وحاول مرة أخرى.',
      );
    } on SocketException {
      throw const TelegramException(
        'تعذر الاتصال بخدمة تيليجرام. تحقق من اتصالك بالإنترنت.',
      );
    } on HandshakeException {
      throw const TelegramException(
        'تعذر تأمين الاتصال بخدمة تيليجرام. حاول مرة أخرى.',
      );
    } on HttpException {
      throw const TelegramException(
        'تعذر الاتصال بخدمة تيليجرام. حاول مرة أخرى بعد قليل.',
      );
    } catch (_) {
      throw const TelegramException(
        'حدث خطأ غير متوقع أثناء الاتصال بتيليجرام.',
      );
    }
  }

  String _friendlyError(int status, Map<String, dynamic> data) {
    final description = (data['description'] as String? ?? '').toLowerCase();
    if (status == 401 || description.contains('unauthorized')) {
      return 'رمز البوت غير صحيح. انسخ الرمز كما هو من BotFather وحاول مرة أخرى.';
    }
    if (description.contains('chat not found')) {
      return 'لم يتم العثور على المحادثة. تأكد من المعرّف ومن أن البوت عضو فيها.';
    }
    if (description.contains('bot was blocked') ||
        description.contains('user is deactivated')) {
      return 'لا يستطيع البوت مراسلة هذه المحادثة. ابدأ محادثة معه أو أضفه إلى المجموعة.';
    }
    if (status == 409) {
      return 'هذا البوت مستخدم في اتصال آخر. أوقف الاتصال الآخر أو الويب هوك ثم أعد المحاولة.';
    }
    if (status == 429) {
      return 'طلبات كثيرة إلى تيليجرام. انتظر قليلاً ثم حاول مرة أخرى.';
    }
    return 'تعذر إكمال الطلب من تيليجرام. تحقق من بيانات الربط وحاول مرة أخرى.';
  }

  Future<TelegramBotInfo> getMe(String token) async {
    final result = await _request(token, 'getMe');
    return TelegramBotInfo(
      id: result['id'] as int? ?? 0,
      username: result['username'] as String? ?? '',
      firstName: result['first_name'] as String? ?? '',
    );
  }

  Future<TelegramChatInfo> getChat({
    required String token,
    required String chatId,
  }) async {
    final result = await _request(
      token,
      'getChat',
      query: {'chat_id': chatId},
    );
    final title = result['title'] as String? ??
        result['username'] as String? ??
        result['first_name'] as String? ??
        'المحادثة';
    return TelegramChatInfo(id: result['id'] as int? ?? 0, title: title);
  }

  Future<void> sendMessage({
    required String token,
    required String chatId,
    required String text,
  }) async {
    await _request(
      token,
      'sendMessage',
      body: {
        'chat_id': chatId,
        'text': text,
        'disable_web_page_preview': true,
      },
    );
  }

  Future<List<TelegramUpdate>> getUpdates({
    required String token,
    required int offset,
  }) async {
    final result = await _request(
      token,
      'getUpdates',
      query: {
        'offset': '$offset',
        'timeout': '0',
        'allowed_updates': '["message"]',
      },
    );
    final list = result['value'];
    if (list is! List) {
      return const [];
    }
    final updates = <TelegramUpdate>[];
    for (final entry in list) {
      if (entry is! Map) {
        continue;
      }
      final updateId = entry['update_id'] as int?;
      final message = entry['message'];
      if (updateId == null || message is! Map) {
        continue;
      }
      final text = message['text'] as String?;
      final chat = message['chat'];
      if (text == null || text.trim().isEmpty || chat is! Map) {
        continue;
      }
      final chatId = chat['id'] as int?;
      if (chatId == null) {
        continue;
      }
      final from = message['from'];
      final senderName = from is Map
          ? ((from['first_name'] as String? ?? '') +
                  ' ' +
                  (from['last_name'] as String? ?? ''))
              .trim()
          : '';
      updates.add(
        TelegramUpdate(
          updateId: updateId,
          chatId: chatId,
          text: text,
          senderName: senderName,
        ),
      );
    }
    return updates;
  }

  void close() {
    _client?.close(force: true);
    _client = null;
  }
}
