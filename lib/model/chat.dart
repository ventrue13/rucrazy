/// Supabase Table: [conversations]
class Conversation {
  final String id;
  final String type; // 'private' or 'group'
  final String name;
  final String? avatarUrl;
  final String? lastMessage;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.type,
    required this.name,
    this.avatarUrl,
    this.lastMessage,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      type: json['type'] ?? 'private',
      name: json['name'] ?? '未命名会话',
      avatarUrl: json['avatar_url'],
      lastMessage: json['last_message'],
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at']).toLocal()
          : DateTime.now(),
    );
  }
}

/// Supabase Table: [messages]
class ChatMessage {
  final int id;
  final String conversationId;
  final String senderId;
  final String content;
  final String messageType; // 'text', 'image', etc.
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final String? status; // local status: 'sending', 'sent', 'failed'

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.messageType,
    required this.createdAt,
    this.metadata,
    this.status,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      content: json['content'] ?? '',
      messageType: json['message_type'] ?? 'text',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
      status: json['status'],
    );
  }
}

// 新增：好友申请模型
class FriendRequest {
  final int id;
  final String senderId;
  final String receiverId;
  final String status;
  final DateTime createdAt;
  // 用于联表查询显示发送者信息
  final Map<String, dynamic>? senderProfile;

  FriendRequest({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
    this.senderProfile,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    return FriendRequest(
      id: json['id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
      senderProfile:
          json['sender']
              as Map<
                String,
                dynamic
              >?, // 对应 Supabase 的 select('*, sender:sender_id(*)')
    );
  }
}
