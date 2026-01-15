import 'package:flutter/material.dart';

import '../module/chat/bot.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // 状态控制：是否是第一次进入
  bool _isFirstTime = true;
  // 状态控制：当前选中的分栏 ("private" 为私聊, "group" 为群聊)
  String _activeTab = "private";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0), // 统一米黄色背景
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _isFirstTime ? _buildWelcomeView() : _buildListView(),
      ),
    );
  }

  // --- 视图 1：首次进入的欢迎页 ---
  Widget _buildWelcomeView() {
    return SafeArea(
      key: const ValueKey("WelcomeView"),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("💬", style: TextStyle(fontSize: 80)),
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
            _buildSelectionBtn(
              "专业发疯",
              () => setState(() => _isFirstTime = false),
            ),
            const SizedBox(height: 15),
            _buildSelectionBtn(
              "温暖疗愈",
              () => setState(() => _isFirstTime = false),
            ),
          ],
        ),
      ),
    );
  }

  // --- 视图 2：消息列表页 ---
  Widget _buildListView() {
    return SafeArea(
      key: const ValueKey("ListView"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏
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
          // 顶部分栏 Tab 切换
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildTabItem("私聊", _activeTab == "private", () {
                  setState(() => _activeTab = "private");
                }),
                const SizedBox(width: 20),
                _buildTabItem("群聊", _activeTab == "group", () {
                  setState(() => _activeTab = "group");
                }),
              ],
            ),
          ),
          const Divider(height: 40, thickness: 1, color: Color(0xFFEEEEEE)),
          // 动态列表内容
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _activeTab == "private"
                  ? _buildPrivateList()
                  : _buildGroupList(),
            ),
          ),
        ],
      ),
    );
  }

  // --- 列表子项渲染 ---

  Widget _buildPrivateList() {
    return ListView(
      key: const ValueKey("PrivateList"),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildChatItem("卡皮巴拉", "今天情绪也很稳定呢...", "12:00", "🐹", () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatBotPage()),
          );
        }),
        const SizedBox(height: 20),
        _buildChatItem("匿名疯友A", "那个...你还在吗？", "昨天", "🎭", () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const ChatBotPage(name: "匿名疯友A", avatar: "🎭"),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildGroupList() {
    return ListView(
      key: const ValueKey("GroupList"),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildChatItem("摸鱼小分队", "老板来了，散会！", "14:20", "🐟", () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatBotPage()),
          );
        }),
        const SizedBox(height: 20),
        _buildChatItem("发疯文学交流群", "这班真的非上不可吗？", "10:05", "🔥", () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatBotPage()),
          );
        }),
      ],
    );
  }

  // --- 基础组件封装 ---

  // 1. 欢迎页风格化按钮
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

  // 2. 聊天项组件
  Widget _buildChatItem(
    String name,
    String msg,
    String time,
    String avatar,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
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
            child: Text(avatar, style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 15),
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
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. Tab 项组件
  Widget _buildTabItem(String title, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isActive ? Colors.black : Colors.grey.shade400,
            ),
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 4,
              width: 30,
              color: Colors.black,
            ),
          if (!isActive) const SizedBox(height: 8),
        ],
      ),
    );
  }
}
