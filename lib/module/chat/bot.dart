import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data.dart';
import '../../model/chat_models.dart';

class ChatBotPage extends StatefulWidget {
  final String name;
  final String avatar;
  final bool isBotMode;
  final String? conversationId;

  const ChatBotPage({
    super.key,
    this.name = "卡皮巴拉",
    this.avatar = "🐹",
    this.isBotMode = true,
    this.conversationId,
  });

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // 核心数据源：混合了本地发送(未确认)和服务器加载(已确认)的消息
  List<ChatMessage> _displayMessages = [];

  // 用于控制 Stream 订阅，退出页面时要取消
  RealtimeChannel? _channel; // 如果用 channel 订阅
  // 或者直接保存 stream subscription
  dynamic _streamSubscription;

  @override
  void initState() {
    super.initState();
    // 如果是 Supabase 模式，初始化数据
    if (!widget.isBotMode) {
      _initSupabaseChat();
    } else {
      // 本地 Bot 模式初始化一条欢迎语
      _displayMessages.add(
        ChatMessage(
          id: -1,
          conversationId: "",
          senderId: "bot",
          content: "你好呀，今天想跟我聊聊什么心事吗？",
          messageType: "text",
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    // 记得取消订阅，防止内存泄漏
    if (_streamSubscription != null) {
      _streamSubscription.cancel();
    }
    super.dispose();
  }

  // --- 初始化监听 (核心修改) ---
  void _initSupabaseChat() {
    if (widget.conversationId == null) return;

    final stream = supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', widget.conversationId!)
        .order('created_at', ascending: true);

    // 手动监听数据流
    _streamSubscription = stream.listen((List<Map<String, dynamic>> data) {
      final newMessages = data.map((e) => ChatMessage.fromJson(e)).toList();

      if (mounted) {
        setState(() {
          // 这里直接覆盖，因为 stream 返回的是全量快照
          // 为了保留那种“乐观更新”的一瞬间流畅感，其实 stream 回来得很快
          // 直接赋值即可，Stream 会把我们刚才手动加进去的“假消息”替换成“真消息”
          _displayMessages = newMessages;
        });
        _scrollToBottom();
      }
    });
  }

  // 滚动到底部
  void _scrollToBottom() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // --- 发送逻辑 ---
  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();

    if (widget.isBotMode) {
      _sendLocalBot(text);
    } else {
      _sendSupabaseOptimistic(text);
    }
  }

  // 本地 Bot 发送
  void _sendLocalBot(String text) {
    setState(() {
      _displayMessages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch, // 临时 ID
          conversationId: "local",
          senderId: "me", // 标记为自己
          content: text,
          messageType: "text",
          createdAt: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();

    // 模拟回复
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _displayMessages.add(
            ChatMessage(
              id: DateTime.now().millisecondsSinceEpoch + 1,
              conversationId: "local",
              senderId: "bot",
              content: "收到：$text (Bot 自动回复)",
              messageType: "text",
              createdAt: DateTime.now(),
            ),
          );
        });
        _scrollToBottom();
      }
    });
  }

  // Supabase 乐观发送 (关键修改)
  Future<void> _sendSupabaseOptimistic(String text) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    // 1. 【乐观更新】不等服务器，先上屏！
    // 创建一个临时的 Message 对象
    final tempMsg = ChatMessage(
      id: -1, // 负数 ID 表示未确认
      conversationId: widget.conversationId!,
      senderId: myId,
      content: text,
      messageType: 'text',
      createdAt: DateTime.now(),
    );

    setState(() {
      _displayMessages.add(tempMsg);
    });
    _scrollToBottom(); // 立即滚动，爽！

    try {
      // 2. 发送真实请求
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
          .eq('id', widget.conversationId!);

      // 注意：这里不需要手动把 tempMsg 删掉，
      // 因为 Stream 马上会收到服务器返回的“真消息”列表，
      // _initSupabaseChat 里的 setState 会用真列表替换掉当前的列表。
    } catch (e) {
      // 发送失败，应该提示用户 (实际项目中可以将那条消息标记为红色感叹号)
      debugPrint("发送失败: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("发送失败，请检查网络")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()), // 统一列表构建逻辑
          _buildInputBar(),
        ],
      ),
    );
  }

  // 统一列表构建
  Widget _buildMessageList() {
    final myId = supabase.auth.currentUser?.id;

    if (_displayMessages.isEmpty) {
      return const Center(
        child: Text("开始聊天吧~", style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      itemCount: _displayMessages.length,
      itemBuilder: (context, index) {
        final msg = _displayMessages[index];

        // 判断是否是自己发的
        // Bot模式下：senderId == 'me' 是自己
        // Supabase模式下：senderId == myId 是自己
        bool isMe;
        if (widget.isBotMode) {
          isMe = msg.senderId == 'me';
        } else {
          isMe = msg.senderId == myId;
        }

        return _buildChatBubble(
          text: msg.content,
          isMe: isMe,
          // 对方头像显示
          avatar: isMe ? "👤" : widget.avatar,
        );
      },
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
          onPressed: () {},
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
                controller: _controller,
                onSubmitted: (_) => _handleSend(),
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
            onTap: _handleSend,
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
