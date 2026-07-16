import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/constants/app_constants.dart';

/// Wraps a single Django Channels WebSocket connection for one conversation.
/// Mirrors the event shapes defined in apps.chat.consumers.ChatConsumer on
/// the backend: {"type": "message"|"typing"|"read", ...}.
class ChatSocketService {
  WebSocketChannel? _channel;
  final _secureStorage = const FlutterSecureStorage();

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _messageController.stream;

  Future<void> connect(int conversationId) async {
    final token = await _secureStorage.read(key: AppConstants.keyAccessToken);
    final uri = Uri.parse('${AppConstants.wsBaseUrl}/chat/$conversationId/?token=$token');
    _channel = WebSocketChannel.connect(uri);

    _channel!.stream.listen(
      (raw) => _messageController.add(jsonDecode(raw as String) as Map<String, dynamic>),
      onError: (error) => _messageController.addError(error),
      onDone: () {},
      cancelOnError: false,
    );
  }

  void sendMessage(String text) {
    _channel?.sink.add(jsonEncode({'type': 'message', 'text': text}));
  }

  void sendTyping(bool isTyping) {
    _channel?.sink.add(jsonEncode({'type': 'typing', 'is_typing': isTyping}));
  }

  void markRead(List<int> messageIds) {
    _channel?.sink.add(jsonEncode({'type': 'read', 'message_ids': messageIds}));
  }

  void dispose() {
    _channel?.sink.close();
    _messageController.close();
  }
}
