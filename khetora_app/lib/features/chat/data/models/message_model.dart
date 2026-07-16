class MessageModel {
  final int id;
  final int conversationId;
  final int senderId;
  final String? senderName;
  final String messageType;
  final String text;
  final String? image;
  final bool isRead;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.senderName,
    required this.messageType,
    required this.text,
    this.image,
    required this.isRead,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'] as int,
        conversationId: json['conversation_id'] as int? ?? json['conversation'] as int? ?? 0,
        senderId: json['sender_id'] as int? ?? json['sender'] as int,
        senderName: json['sender_name'] as String?,
        messageType: json['message_type'] as String? ?? 'text',
        text: json['text'] as String? ?? '',
        image: json['image'] as String?,
        isRead: json['is_read'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
