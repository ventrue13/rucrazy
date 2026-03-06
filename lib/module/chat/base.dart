import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/chat.dart';
import '../treehole/detail.dart';

/// 抽象基类 Widget
abstract class BaseChatPage extends StatefulWidget {
  final String name;
  final String avatar;

  const BaseChatPage({super.key, required this.name, required this.avatar});
}

/// 抽象基类 State
abstract class BaseChatPageState<T extends BaseChatPage> extends State<T> {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<ChatMessage> displayMessages = [];
  final SupabaseClient supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    initChat();
  }

  @override
  void dispose() {
    textController.dispose();
    scrollController.dispose();
    disposeChat();
    super.dispose();
  }

  void initChat();
  void disposeChat();
  void onSendMessage(String text);
  void onOpenSettings() {}

  void scrollToBottom() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void handleSendButton() {
    final text = textController.text.trim();
    if (text.isEmpty) return;
    textController.clear();
    onSendMessage(text);
  }

  void addMessageToUI(ChatMessage msg) {
    if (mounted) {
      setState(() {
        // 去重处理，防止乐观更新闪烁
        displayMessages.removeWhere(
          (e) => e.id == msg.id || (e.id == -1 && e.content == msg.content),
        );
        displayMessages.add(msg);
      });
      scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    final myId = supabase.auth.currentUser?.id;

    if (displayMessages.isEmpty) {
      return const Center(
        child: Text("开始聊天吧~", style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: displayMessages.length,
      itemBuilder: (context, index) {
        final msg = displayMessages[index];
        bool isMe =
            msg.senderId == 'me' || (myId != null && msg.senderId == myId);

        Widget contentBubble;
        if (msg.messageType == 'post_share') {
          contentBubble = _buildShareCard(msg, isMe);
        } else {
          contentBubble = _buildChatBubble(
            text: msg.content,
            isMe: isMe,
            avatar: isMe ? "👤" : getAvatarForHeader(),
          );
        }

        // 判断是否需要显示时间戳 (超过5分钟显示一次)
        bool showTime = true;
        if (index > 0) {
          final prevMsg = displayMessages[index - 1];
          final diff = msg.createdAt.difference(prevMsg.createdAt).inMinutes;
          if (diff < 5) showTime = false;
        }

        return Column(
          children: [
            if (showTime) _buildTimestamp(msg.createdAt),
            contentBubble,
          ],
        );
      },
    );
  }

  Widget _buildShareCard(ChatMessage msg, bool isMe) {
    final post = msg.metadata ?? {};
    final String postContent = post['content'] ?? msg.content;
    final bool isAnon = post['is_anonymous'] ?? true;
    final String authorName = isAnon
        ? "神秘路人"
        : (post['profiles']?['username'] ?? "路人");

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) _buildAvatar(getAvatarForHeader()),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PostDetailPage(post: post),
                ),
              );
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.65,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isMe ? 20 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.link,
                        size: 14,
                        color: Colors.blueAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "树洞分享",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "“ $postContent ”",
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "来自: $authorName",
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isMe) _buildAvatar("👤"),
        ],
      ),
    );
  }

  Widget _buildTimestamp(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        "$hour:$minute",
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        getTitle(),
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_horiz, color: Colors.black),
          onPressed: onOpenSettings,
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: const Color(0xFFF0F0F0), height: 1.0),
      ),
    );
  }

  /// Override this in subclasses to provide a dynamic title (e.g., fetched profile)
  String getTitle() => widget.name;

  /// Override to provide a dynamic avatar for header-related UI
  String getAvatarForHeader() => widget.avatar;

  Widget _buildChatBubble({
    required String text,
    required bool isMe,
    required String avatar,
    String? status,
    ChatMessage? message,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) _buildAvatar(getAvatarForHeader()),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? Colors.black : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isMe ? 20 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 20),
                ),
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: isMe ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // status indicator for messages sent by me
          if (isMe) ...[
            if (status == 'sending')
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (status == 'failed')
              GestureDetector(
                onTap: () {
                  if (message != null) _retryMessage(message);
                },
                child: const Icon(Icons.error, color: Colors.red, size: 18),
              )
            else
              _buildAvatar("👤"),
          ] else ...[
            if (isMe) _buildAvatar("👤"),
          ],
        ],
      ),
    );
  }

  void _retryMessage(ChatMessage msg) {
    // remove failed temporary message(s) matching content
    if (!mounted) return;
    setState(() {
      displayMessages.removeWhere(
        (m) => m.id == -1 && m.content == msg.content && m.status == 'failed',
      );
    });
    // re-send using subclass implementation
    onSendMessage(msg.content);
  }

  Widget _buildAvatar(String content) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: const Color(0xFFF0F0F0),
      backgroundImage: content.startsWith('http')
          ? NetworkImage(content)
          : null,
      child: !content.startsWith('http')
          ? Text(content, style: const TextStyle(fontSize: 20))
          : null,
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32), // 底部留出安全区
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: textController,
                onSubmitted: (_) => handleSendButton(),
                textInputAction: TextInputAction.send,
                decoration: const InputDecoration(
                  hintText: "发消息...",
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: handleSendButton,
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_upward,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
