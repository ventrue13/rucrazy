import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/chat.dart';
import '../treehole/detail.dart';
import '../../widgets/crazy_ui.dart';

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
            child: CrazyCard(
              color: const Color(0xFFF3F4F6),
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.link,
                          size: 14,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "树洞分享",
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "“ $postContent ”",
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.black87,
                      ),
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
      leading: Center(
        child: CrazyIconButton(
          icon: Icons.arrow_back_ios_new,
          onTap: () => Navigator.pop(context),
          size: 18,
        ),
      ),
      title: Text(
        getTitle(),
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      actions: [
        CrazyIconButton(
          icon: Icons.more_horiz,
          onTap: onOpenSettings,
          size: 20,
        ),
        const SizedBox(width: 16),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: const Color(0xFFF3F4F6), height: 1.0),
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
                color: isMe ? Colors.black : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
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
    return CrazyAvatar(
      avatarUrl: content.startsWith('http') ? content : null,
      fallbackText: !content.startsWith('http') ? content : null,
      size: 40,
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32), // 底部留出安全区
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF3F4F6), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: textController,
                onSubmitted: (_) => handleSendButton(),
                textInputAction: TextInputAction.send,
                decoration: const InputDecoration(
                  hintText: "发消息...",
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          CrazyIconButton(
            icon: Icons.arrow_upward,
            onTap: handleSendButton,
            bgColor: Colors.black,
            iconColor: Colors.white,
            size: 20,
          ),
        ],
      ),
    );
  }
}
