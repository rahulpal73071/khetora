import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final _dio = DioClient().dio;

  Future<List<ConversationModel>> fetchConversations() async {
    final response = await _dio.get(ApiEndpoints.conversations);
    return (response.data['results'] as List).map((e) => ConversationModel.fromJson(e)).toList();
  }

  Future<ConversationModel> startConversation({required int recipientId, String? listingType, int? listingId}) async {
    final response = await _dio.post(ApiEndpoints.startConversation, data: {
      'recipient_id': recipientId,
      if (listingType != null) 'listing_type': listingType,
      if (listingId != null) 'listing_id': listingId,
    });
    return ConversationModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<MessageModel>> fetchMessages(int conversationId) async {
    final response = await _dio.get(ApiEndpoints.conversationMessages(conversationId));
    return (response.data['results'] as List).map((e) => MessageModel.fromJson(e)).toList();
  }
}

final chatRepositoryProvider = Provider((ref) => ChatRepository());
