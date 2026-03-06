import 'package:flutter/material.dart';
import '../../model/chat.dart';
import 'base.dart';
import 'settings.dart'; // Import the new settings page

class ConversationPage extends BaseChatPage {
  final String conversationId;
  // It is recommended to pass the target user info from the list page
  // But for now we use the base class name/avatar
  const ConversationPage({
    super.key,
    required this.conversationId,
    super.name = "聊天对象",
    super.avatar = "👤",
  });

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends BaseChatPageState<ConversationPage> {
  // 保存 Stream 订阅句柄
  dynamic _streamSubscription;
  String? _targetUserId;
  String? _displayName;
  String? _displayAvatar;

  @override
  void initChat() {
    _fetchTargetUserId();
    // 订阅数据库变更
    final stream = supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', widget.conversationId)
        .order('created_at', ascending: true);

    _streamSubscription = stream.listen((List<Map<String, dynamic>> data) {
      final newMessages = data.map((e) => ChatMessage.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          displayMessages = newMessages;
        });
        scrollToBottom();
      }
    });
  }

  /// Helper to find the other person in a private chat
  Future<void> _fetchTargetUserId() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    await supabase
        .from('conversation_participants')
        .update({'last_read_at': DateTime.now().toIso8601String()})
        .eq('conversation_id', widget.conversationId)
        .eq('user_id', myId);

    try {
      final data = await supabase
          .from('conversation_participants')
          .select('user_id')
          .eq('conversation_id', widget.conversationId)
          .neq('user_id', myId)
          .maybeSingle();

      if (data != null && mounted) {
        setState(() {
          _targetUserId = data['user_id'];
        });
        // Fetch profile to update title/avatar
        _fetchTargetProfile();
      }
    } catch (e) {
      debugPrint("Could not fetch target user: $e");
    }
  }

  Future<void> _fetchTargetProfile() async {
    if (_targetUserId == null) return;
    try {
      final prof = await supabase
          .from('profiles')
          .select('username,avatar_url,gender,birthday')
          .eq('id', _targetUserId!)
          .maybeSingle();

      if (prof != null && mounted) {
        setState(() {
          _displayName = prof['username'] ?? _displayName;
          _displayAvatar = prof['avatar_url'] ?? _displayAvatar;
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch target profile: $e');
    }
  }

  @override
  String getTitle() => _displayName ?? widget.name;

  @override
  String getAvatarForHeader() => _displayAvatar ?? widget.avatar;

  @override
  void disposeChat() {
    if (_streamSubscription != null) {
      _streamSubscription.cancel();
    }
  }

  @override
  Future<void> onSendMessage(String text) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    // 1. 乐观更新 (先上屏)
    final tempMsg = ChatMessage(
      id: -1,
      conversationId: widget.conversationId,
      senderId: myId,
      content: text,
      messageType: 'text',
      createdAt: DateTime.now(),
      status: 'sending',
    );
    addMessageToUI(tempMsg);

    try {
      // 2. 插入数据库
      await supabase.from('messages').insert({
        'conversation_id': widget.conversationId,
        'sender_id': myId,
        'content': text,
        'message_type': 'text',
      });

      // 3. 更新会话最后一条消息
      await supabase
          .from('conversations')
          .update({
            'last_message': text,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', widget.conversationId);

      // 4. Update local message status upon success: Stream will push real message
      //    but in case of delay, mark temp messages as sent.
      if (mounted) {
        setState(() {
          displayMessages = displayMessages.map((m) {
            if (m.id == -1 && m.content == text) {
              return ChatMessage(
                id: m.id,
                conversationId: m.conversationId,
                senderId: m.senderId,
                content: m.content,
                messageType: m.messageType,
                createdAt: m.createdAt,
                metadata: m.metadata,
                status: 'sent',
              );
            }
            return m;
          }).toList();
        });
      }
    } catch (e) {
      debugPrint("发送失败: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("发送失败，请检查网络")));
        // mark message as failed locally
        setState(() {
          displayMessages = displayMessages.map((m) {
            if (m.id == -1 && m.content == text) {
              return ChatMessage(
                id: m.id,
                conversationId: m.conversationId,
                senderId: m.senderId,
                content: m.content,
                messageType: m.messageType,
                createdAt: m.createdAt,
                metadata: m.metadata,
                status: 'failed',
              );
            }
            return m;
          }).toList();
        });
      }
    }
  }

  @override
  void onOpenSettings() {
    if (_targetUserId == null) {
      // Ideally you should pass the target ID from the previous screen
      // If fetching fails, we can't open settings properly for User Actions
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("正在获取用户信息，请稍后...")));
      _fetchTargetUserId(); // Retry
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatSettingsPage(
          conversationId: widget.conversationId,
          targetUserId: _targetUserId!,
          targetName: _displayName ?? widget.name,
          targetAvatar: _displayAvatar ?? widget.avatar,
        ),
      ),
    );
  }
}
