import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/conversation_model.dart';
import '../data/models/message_model.dart';
import '../data/repository/chat_repository.dart';
import '../services/chat_socket_service.dart';

final conversationsProvider = FutureProvider<List<ConversationModel>>((ref) async {
  return ref.watch(chatRepositoryProvider).fetchConversations();
});

class ChatRoomState {
  final List<MessageModel> messages;
  final bool isLoading;
  final bool isOtherUserTyping;
  final String? errorMessage;

  const ChatRoomState({this.messages = const [], this.isLoading = true, this.isOtherUserTyping = false, this.errorMessage});

  ChatRoomState copyWith({List<MessageModel>? messages, bool? isLoading, bool? isOtherUserTyping, String? errorMessage}) {
    return ChatRoomState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isOtherUserTyping: isOtherUserTyping ?? this.isOtherUserTyping,
      errorMessage: errorMessage,
    );
  }
}

/// Combines the REST message-history fetch with the live WebSocket stream:
/// history loads once on open, then new messages/typing/read-receipt events
/// stream in and are merged into state in realtime.
class ChatRoomNotifier extends StateNotifier<ChatRoomState> {
  ChatRoomNotifier(this._repository, this.conversationId) : super(const ChatRoomState()) {
    _init();
  }

  final ChatRepository _repository;
  final int conversationId;
  final _socketService = ChatSocketService();

  Future<void> _init() async {
    try {
      final history = await _repository.fetchMessages(conversationId);
      state = state.copyWith(messages: history.reversed.toList(), isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Could not load message history.');
    }

    await _socketService.connect(conversationId);
    _socketService.events.listen(_handleSocketEvent);
  }

  void _handleSocketEvent(Map<String, dynamic> event) {
    switch (event['type']) {
      case 'message':
        final message = MessageModel.fromJson(event['message'] as Map<String, dynamic>);
        state = state.copyWith(messages: [message, ...state.messages]);
        break;
      case 'typing':
        state = state.copyWith(isOtherUserTyping: event['is_typing'] as bool);
        break;
    }
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    _socketService.sendMessage(text.trim());
  }

  void sendTyping(bool isTyping) => _socketService.sendTyping(isTyping);

  @override
  void dispose() {
    _socketService.dispose();
    super.dispose();
  }
}

final chatRoomProvider = StateNotifierProvider.autoDispose.family<ChatRoomNotifier, ChatRoomState, int>((ref, conversationId) {
  return ChatRoomNotifier(ref.watch(chatRepositoryProvider), conversationId);
});
