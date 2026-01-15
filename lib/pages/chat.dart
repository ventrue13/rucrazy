import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // 模拟状态：是否是第一次进入。实际开发中可从 SharedPreferences 读取。
  bool _isFirstTime = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      // 使用 AnimatedSwitcher 让页面切换更平滑
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _isFirstTime ? _buildWelcomeView() : _buildListView(),
      ),
    );
  }

  // --- 视图 1：首次进入的欢迎页 (对应 image_86a577.png) ---
  Widget _buildWelcomeView() {
    return SafeArea(
      key: const ValueKey("WelcomeView"),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              size: 100,
              color: Colors.black,
            ),
            const SizedBox(height: 30),
            const Text(
              "“俺们山东话，拉呱就是唠嗑～”",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              "在这里，您可以和任何有趣的灵魂开启对话。",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "选择对话风格",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // 选项按钮 1
            _buildSelectionBtn(
              "专业发疯",
              () => setState(() => _isFirstTime = false),
            ),
            const SizedBox(height: 15),
            // 选项按钮 2
            _buildSelectionBtn(
              "温暖疗愈",
              () => setState(() => _isFirstTime = false),
            ),
          ],
        ),
      ),
    );
  }

  // --- 视图 2：消息列表页 (对应 image_86a5ef.png) ---
  Widget _buildListView() {
    return SafeArea(
      key: const ValueKey("ListView"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: const [
                Text(
                  "拉呱",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.chat_bubble_outline, size: 28),
              ],
            ),
          ),
          // 顶部分栏 Tab
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildTabItem("私聊", true),
                const SizedBox(width: 20),
                _buildTabItem("群聊", false),
              ],
            ),
          ),
          const Divider(height: 40, thickness: 1, color: Color(0xFFEEEEEE)),
          // 消息列表
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildChatItem("卡皮巴拉", "今天情绪也很稳定呢...", "12:00", "🐹"),
                const SizedBox(height: 20),
                _buildChatItem("匿名疯友A", "那个...你还在吗？", "昨天", "🎭"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 辅助组件库 ---

  // 风格化选择按钮 (带硬阴影)
  Widget _buildSelectionBtn(String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18),
          ],
        ),
      ),
    );
  }

  // 消息列表项 (image_86a5ef)
  Widget _buildChatItem(
    String name,
    String msg,
    String time,
    String avatarEmoji,
  ) {
    return GestureDetector(
      onTap: () {
        /* 预留空实现 */
      },
      child: Row(
        children: [
          // 风格化头像
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(width: 2.5, color: Colors.black),
              boxShadow: const [
                BoxShadow(offset: Offset(3, 3), color: Colors.black),
              ],
            ),
            alignment: Alignment.center,
            child: Text(avatarEmoji, style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 15),
          // 文字内容
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  msg,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tab 项
  Widget _buildTabItem(String title, bool isActive) {
    return GestureDetector(
      onTap: () {
        /* 预留空实现 */
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: isActive ? Colors.black : Colors.grey.shade400,
            ),
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 4,
              width: 25,
              color: Colors.black,
            ),
        ],
      ),
    );
  }
}
