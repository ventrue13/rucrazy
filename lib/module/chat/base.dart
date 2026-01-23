import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/chat.dart';
// 引入 DetailPage 以便点击跳转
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
          duration: const Duration(milliseconds: 300),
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
        displayMessages.add(msg);
      });
      scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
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
      padding: const EdgeInsets.all(20),
      itemCount: displayMessages.length,
      itemBuilder: (context, index) {
        final msg = displayMessages[index];
        bool isMe =
            msg.senderId == 'me' || (myId != null && msg.senderId == myId);

        // --- 修改点：根据消息类型渲染不同卡片 ---
        Widget contentBubble;
        if (msg.messageType == 'post_share') {
          contentBubble = _buildShareCard(msg, isMe);
        } else {
          // 默认文本
          contentBubble = _buildChatBubble(
            text: msg.content,
            isMe: isMe,
            avatar: isMe ? "👤" : widget.avatar,
          );
        }

        return Column(
          children: [_buildTimestamp(msg.createdAt), contentBubble],
        );
      },
    );
  }

  // --- 新增：分享卡片 UI ---
  Widget _buildShareCard(ChatMessage msg, bool isMe) {
    // 假设 msg.metadata 包含 post 数据，如果没有则使用 content 做保底
    // 注意：ChatMessage 模型需要支持 metadata 字段解析，如果未在模型中定义，
    // 这里可能需要调整或直接从 json 转换。
    // 假定 ChatMessage 已有 dynamic metadata 字段。
    final post = msg.metadata ?? {};
    final String postContent = post['content'] ?? msg.content;
    final bool isAnon = post['is_anonymous'] ?? true;
    final String authorName = isAnon
        ? "神秘路人"
        : (post['profiles']?['username'] ?? "路人");

    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) _buildAvatar(widget.avatar),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              // 跳转回详情页
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PostDetailPage(post: post),
                ),
              );
            },
            child: Container(
              width: 240,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(width: 2.5, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(4, 4), color: Colors.black),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE0F2FE), // Light Blue
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.share,
                          size: 14,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "蛐蛐分享",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    height: 20,
                    thickness: 1.5,
                    color: Colors.black12,
                  ),
                  Text(
                    "“ $postContent ”",
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        "来自: $authorName",
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 10,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (isMe) _buildAvatar("👤"),
        ],
      ),
    );
  }

  Widget _buildTimestamp(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        "$hour:$minute",
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leadingWidth: 70,
      centerTitle: false,
      shape: const Border(bottom: BorderSide(color: Colors.black, width: 2)),
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          widget.avatar.startsWith('http')
              ? CircleAvatar(
                  backgroundImage: NetworkImage(widget.avatar),
                  radius: 16,
                )
              : Text(widget.avatar, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Text(
            widget.name,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_horiz, color: Colors.black),
          onPressed: onOpenSettings,
        ),
      ],
    );
  }

  Widget _buildChatBubble({
    required String text,
    required bool isMe,
    required String avatar,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) _buildAvatar(avatar),
          const SizedBox(width: 12),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(width: 2.5, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(4, 4), color: Colors.black),
                ],
              ),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                  color: Color(0xFF333333),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (isMe) _buildAvatar("👤"),
        ],
      ),
    );
  }

  Widget _buildAvatar(String content) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(width: 2.5, color: Colors.black),
      ),
      alignment: Alignment.center,
      child: content.startsWith('http')
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                content,
                fit: BoxFit.cover,
                width: 45,
                height: 45,
              ),
            )
          : Text(content, style: const TextStyle(fontSize: 28)),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 55,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(width: 2, color: Colors.black),
              ),
              child: TextField(
                controller: textController,
                onSubmitted: (_) => handleSendButton(),
                decoration: const InputDecoration(
                  hintText: "输入消息...",
                  hintStyle: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: handleSendButton,
            child: Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(offset: Offset(2, 2), color: Colors.grey),
                ],
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
