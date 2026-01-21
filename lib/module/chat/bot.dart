import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/chat_models.dart';
import 'base.dart';

class ChatBotPage extends BaseChatPage {
  const ChatBotPage({super.key, super.name = "AI 助手", super.avatar = "🤖"});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends BaseChatPageState<ChatBotPage> {
  @override
  void initChat() {
    // 1. 初始化欢迎语
    addMessageToUI(
      ChatMessage(
        id: -1,
        conversationId: "local_bot",
        senderId: "bot",
        content: "你好呀！我是你的 AI 助手，有什么可以帮你的吗？",
        messageType: "text",
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  void disposeChat() {
    // Bot 模式没有需要销毁的 Stream
  }

  @override
  Future<void> onSendMessage(String text) async {
    // 1. 先将用户消息上屏
    addMessageToUI(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch,
        conversationId: "local_bot",
        senderId: "me",
        content: text,
        messageType: "text",
        createdAt: DateTime.now(),
      ),
    );

    try {
      // 2. 调用 Supabase Edge Function
      // 假设云函数名为 'ai_chat_bot'
      final FunctionResponse response = await supabase.functions.invoke(
        'hello-world',
        body: {'name': text},
      );

      // 3. 解析云函数返回的数据
      // 假设返回格式为: { "reply": "AI的回复内容..." }
      final data = response.data;
      final String botReply = data['message'] ?? "Bot 似乎在发呆...";

      // 4. 将 Bot 回复上屏
      addMessageToUI(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch + 1,
          conversationId: "local_bot",
          senderId: "bot",
          content: botReply,
          messageType: "text",
          createdAt: DateTime.now(),
        ),
      );
    } on FunctionException catch (e) {
      debugPrint("Edge Function Error: $e");
      _showError("Bot 出错了: $e");
    } catch (e) {
      debugPrint("Network Error: $e");
      _showError("网络错误，请稍后再试");
    }
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }
}
