import '../../../auth/data/models/user_model.dart';
import 'message_model.dart';

class ConversationModel {
  final int id;
  final String? listingType;
  final int? listingId;
  final UserModel? otherParticipant;
  final MessageModel? lastMessage;
  final int unreadCount;
  final DateTime? lastMessageAt;

  ConversationModel({
    required this.id,
    this.listingType,
    this.listingId,
    this.otherParticipant,
    this.lastMessage,
    required this.unreadCount,
    this.lastMessageAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) => ConversationModel(
        id: json['id'] as int,
        listingType: json['listing_type'] as String?,
        listingId: json['listing_id'] as int?,
        otherParticipant: json['other_participant'] != null ? UserModel.fromJson(json['other_participant']) : null,
        lastMessage: json['last_message'] != null ? MessageModel.fromJson(json['last_message']) : null,
        unreadCount: json['unread_count'] as int? ?? 0,
        lastMessageAt: json['last_message_at'] != null ? DateTime.tryParse(json['last_message_at'] as String) : null,
      );
}
