import 'package:flutter/material.dart';
import 'package:mad/config.dart';

class HealingPage extends StatelessWidget {
  final Function(int)? onNavigate;
  const HealingPage({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9EC), // 统一的米黄色背景
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部标题栏
              Row(
                children: [
                  GestureDetector(
                    onTap: () => onNavigate?.call(0),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(width: 2, color: Colors.black),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        size: 28,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  const Text(
                    "治愈 📊",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              const Text(
                "治愈",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 20),

              // 测评项目列表
              _buildTestItem(
                title: "受气包",
                sub: "RELEASE",
                bgColor: const Color(0xFFFFF1F0),
                textColor: const Color(0xFFF87171),
                icon: Icons.delete_outline,
                iconColor: Colors.red,
                onTap: () => onNavigate?.call(PageIndex.healingAngry.index),
              ),
              const SizedBox(height: 20),
              _buildTestItem(
                title: "电子宠物",
                sub: "PETS",
                bgColor: const Color(0xFFF6FFED),
                textColor: const Color(0xFF4ADE80),
                icon: Icons.pets_outlined,
                iconColor: Colors.green,
                onTap: () => onNavigate?.call(PageIndex.healingPets.index),
              ),
              const SizedBox(height: 20),
              _buildTestItem(
                title: "疯值测评",
                sub: "TESTING",
                bgColor: const Color(0xFFF9F0FF),
                textColor: const Color(0xFFC084FC),
                icon: Icons.military_tech_outlined,
                iconColor: Colors.purple,
                onTap: () => onNavigate?.call(PageIndex.healingMad.index),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 构建单个测评卡片
  Widget _buildTestItem({
    required String title,
    required String sub,
    required Color bgColor,
    required Color textColor,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2.5, color: Colors.black),
          // Neubrutalism 核心：硬阴影
          boxShadow: const [
            BoxShadow(offset: Offset(5, 5), color: Colors.black),
          ],
        ),
        child: Row(
          children: [
            // 左侧图标容器
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(width: 1.5, color: Colors.black),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 30),
            ),
            const SizedBox(width: 15),
            // 中间文字
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 14,
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // 右侧箭头
            const Icon(Icons.chevron_right, color: Color(0xFFCCCCCC), size: 30),
          ],
        ),
      ),
    );
  }
}
