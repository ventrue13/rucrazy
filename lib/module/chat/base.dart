import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/chat_models.dart';

/// 抽象基类 Widget
abstract class BaseChatPage extends StatefulWidget {
  final String name;
  final String avatar;

  const BaseChatPage({super.key, required this.name, required this.avatar});
}

/// 抽象基类 State
/// 使用泛型 T 继承 BaseChatPage，以便子类 State 可以访问子类 Widget 的属性
abstract class BaseChatPageState<T extends BaseChatPage> extends State<T> {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // 将变量公开给子类使用
  List<ChatMessage> displayMessages = [];

  // 获取 Supabase 实例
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

  // --- 抽象方法：由子类实现具体业务逻辑 ---

  /// 初始化逻辑 (例如：订阅流 或 添加欢迎语)
  void initChat();

  /// 销毁逻辑 (例如：取消订阅)
  void disposeChat();

  /// 处理发送消息的具体逻辑 (云函数 或 数据库插入)
  void onSendMessage(String text);

  /// 处理打开设置页面的逻辑
  void onOpenSettings() {}

  // --- 公共方法 ---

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

  // 辅助方法：添加消息并刷新 UI
  void addMessageToUI(ChatMessage msg) {
    if (mounted) {
      setState(() {
        displayMessages.add(msg);
      });
      scrollToBottom();
    }
  }

  // --- UI 构建 ---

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

        // 判断是否是自己
        bool isMe =
            msg.senderId == 'me' || (myId != null && msg.senderId == myId);

        return Column(
          children: [
            // 时间戳显示 (Add timestamp display)
            _buildTimestamp(msg.createdAt),
            _buildChatBubble(
              text: msg.content,
              isMe: isMe,
              avatar: isMe ? "👤" : widget.avatar,
            ),
          ],
        );
      },
    );
  }

  // Format and build timestamp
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
          // Trigger the abstract method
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
