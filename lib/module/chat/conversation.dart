import 'package:flutter/material.dart';
import '../../model/chat.dart';
import 'base.dart';
import 'settings.dart'; // Import the new settings page

class ConversationPage extends BaseChatPage {
  final String chatId;
  // It is recommended to pass the target user info from the list page
  // But for now we use the base class name/avatar
  const ConversationPage({
    super.key,
    required this.chatId,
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
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', widget.chatId)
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
        .from('chat_participants')
        .update({'last_read_at': DateTime.now().toIso8601String()})
        .eq('chat_id', widget.chatId)
        .eq('user_id', myId);

    try {
      final data = await supabase
          .from('chat_participants')
          .select('user_id')
          .eq('chat_id', widget.chatId)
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
      chatId: widget.chatId,
      senderId: myId,
      content: text,
      messageType: 'text',
      createdAt: DateTime.now(),
      status: 'sending',
    );
    addMessageToUI(tempMsg);

    try {
      // 2. 插入数据库
      await supabase.from('chat_messages').insert({
        'chat_id': widget.chatId,
        'sender_id': myId,
        'content': text,
        'message_type': 'text',
      });

      // 3. 更新本地消息状态
      if (mounted) {
        setState(() {
          displayMessages = displayMessages.map((m) {
            if (m.id == -1 && m.content == text) {
              return ChatMessage(
                id: m.id,
                chatId: m.chatId,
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
                chatId: m.chatId,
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
          chatId: widget.chatId,
          targetUserId: _targetUserId!,
          targetName: _displayName ?? widget.name,
          targetAvatar: _displayAvatar ?? widget.avatar,
        ),
      ),
    );
  }
}
