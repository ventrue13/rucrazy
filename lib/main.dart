import 'package:flutter/material.dart';
import 'package:mad/fortune_page.dart';

import 'home_page.dart';
import 'tree_hole_page.dart';
import 'healing_page.dart';
import 'profile_page.dart';

import 'healing/angry.dart';
import 'healing/mad.dart';
import 'healing/pets.dart';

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
        scaffoldBackgroundColor: const Color(0xFFF9F9EC),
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
    final List<Widget> pages = [
      HomePage(onNavigate: (index) => setState(() => _selectedIndex = index)),
      TreeHolePage(onBack: () => setState(() => _selectedIndex = 0)),
      HealingPage(
        onNavigate: (index) => setState(() => _selectedIndex = index),
      ),
      ProfilePage(),
      HealingAngryPage(onBack: () => setState(() => _selectedIndex = 0)),
      HealingPetsPage(onBack: () => setState(() => _selectedIndex = 0)),
      HealingMadPage(onBack: () => setState(() => _selectedIndex = 0)),
      FortunePage(onBack: () => setState(() => _selectedIndex = 0)),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home_outlined, "主页", 0),
            _buildNavItem(Icons.chat_bubble_outline, "蛐蛐", 1),
            _buildNavItem(Icons.sentiment_satisfied_alt, "疗愈", 2),
            _buildNavItem(Icons.person_outline, "我的", 3),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isSelected ? Colors.yellow : Colors.white),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.yellow : Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
