import 'package:flutter/material.dart';

class ChatBotPage extends StatefulWidget {
  final String name;
  final String avatar;

  const ChatBotPage({super.key, this.name = "卡皮巴拉", this.avatar = "🐹"});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _controller = TextEditingController();

  // 模拟初始消息列表
  final List<Map<String, dynamic>> _messages = [
    {"isMe": false, "text": "你好呀，今天想跟我聊聊什么心事吗？我的情绪一直很稳定的哦。"},
  ];

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _messages.add({"isMe": true, "text": _controller.text});
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 背景色采用图片中的淡米黄色
      backgroundColor: const Color(0xFFFDFDF0),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // 1. 消息展示区
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildChatBubble(_messages[index]);
              },
            ),
          ),
          // 2. 底部输入区
          _buildInputBar(),
        ],
      ),
    );
  }

  // 自定义 AppBar (还原图片顶部)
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
          Text(widget.avatar, style: const TextStyle(fontSize: 24)),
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

  // 消息气泡组件 (还原 image_896f4c)
  Widget _buildChatBubble(Map<String, dynamic> msg) {
    bool isMe = msg['isMe'];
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
                msg['text'],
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

  // 头像组件 (带黑边小方块)
  Widget _buildAvatar(String emoji) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(width: 2.5, color: Colors.black),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 28)),
    );
  }

  // 底部输入栏 (还原图片底部)
  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 40), // 适配底部刘海屏
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black, width: 2)),
      ),
      child: Row(
        children: [
          // 输入框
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
                onSubmitted: (_) => _sendMessage(),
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
          // 发送按钮 (圆形黑色)
          GestureDetector(
            onTap: _sendMessage,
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
