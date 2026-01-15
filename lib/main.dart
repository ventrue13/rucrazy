import 'package:flutter/material.dart';

import 'config.dart';
import 'home.dart';
import 'pages/angry.dart';
import 'pages/chat.dart';
import 'pages/fortune.dart';
// import 'pages/mad.dart';
import 'pages/pets.dart';
import 'pages/profile.dart';
import 'pages/surprise.dart';
import 'pages/quiz.dart';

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
      HomePage(onNavigate: (index) => setState(() => _selectedIndex = index)),
      TreeHolePage(onBack: () => setState(() => _selectedIndex = 0)),
      const ProfilePage(),
      ReliefPage(onBack: () => setState(() => _selectedIndex = 0)),
      PetsPage(onBack: () => setState(() => _selectedIndex = 0)),
      // QuizPage (通过导航栏点击进入的默认状态)
      const TestingQuizPage(quizType: QuizType.mentalFatigue),
      FortunePage(onBack: () => setState(() => _selectedIndex = 0)),
      SurprisePage(onBack: () => setState(() => _selectedIndex = 0)),
    ];

    return Scaffold(
      // 使用 IndexedStack 保持页面状态 (这样首页的疯值在切换Tab后不会重置)
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(30),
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
            _buildNavItem(Icons.home_rounded, "主页", PageIndex.home.index),
            _buildNavItem(
              Icons.chat_bubble_outline_rounded,
              "蛐蛐",
              PageIndex.chat.index,
            ),
            _buildNavItem(
              Icons.sentiment_satisfied_alt_rounded,
              "疗愈",
              PageIndex.pets.index,
            ),
            _buildNavItem(
              Icons.person_outline_rounded,
              "我的",
              PageIndex.profile.index,
            ),
          ],
        ),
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
                color: Colors.white.withOpacity(0.2),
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
