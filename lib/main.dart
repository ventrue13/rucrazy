import 'package:flutter/material.dart';
import 'package:mad/module/chat/bot.dart';

import 'page/home.dart';
import 'page/chat.dart';
import 'page/healing.dart';
import 'page/profile.dart';

void main() {
  runApp(const CrazyHubApp());
}

class CrazyHubApp extends StatelessWidget {
  const CrazyHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFDFDF5),
        fontFamily: 'sans-serif',
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // 页面列表，顺序必须与 config.dart 中的 PageIndex 严格一致
    final List<Widget> pages = [
      const HomePage(),
      const ChatPage(),
      const HealingSpacePage(),
      ProfilePage(onBack: () => setState(() => _selectedIndex = 0)),
    ];

    return Scaffold(
      // 使用 IndexedStack 保持页面状态 (这样首页的疯值在切换Tab后不会重置)
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none, // 关键：允许子组件超出父组件边界
        children: [
          // 1. 底层黑色导航长条
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            height: 65, // 固定高度，方便圆圈超出
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(35),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_rounded, "主页", 0),
                _buildNavItem(Icons.chat_bubble_outline_rounded, "拉呱", 1),
                // 中间留出空位给大圆圈
                const SizedBox(width: 60),
                _buildNavItem(Icons.sentiment_satisfied_alt_rounded, "疗愈", 2),
                _buildNavItem(Icons.person_outline_rounded, "我的", 3),
              ],
            ),
          ),

          // 2. 顶层大圆圈按钮 (比黑框高，产生凸起效果)
          Positioned(
            bottom: 25, // 调整这个值来控制圆圈向上凸起的程度
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatBotPage()),
                );
              },
              child: Container(
                width: 90, // 圆圈直径大于黑框高度
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4), // 加厚白边更显眼
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFFFDE047) : Colors.white,
              size: 26,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFFFDE047) : Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
