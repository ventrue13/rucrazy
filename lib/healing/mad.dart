import 'package:flutter/material.dart';
import 'quiz.dart';

class HealingMadPage extends StatelessWidget {
  final Function()? onBack;
  const HealingMadPage({super.key, required this.onBack});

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
                    onTap: () => onBack?.call(),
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
                    "疯值测评 📊",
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
                "趣味测评实验室",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 20),

              // 测评项目列表
              _buildTestItem(
                emoji: "🤯",
                title: "精神内耗等级测试",
                subtitle: "共 3 题 · 点亮星级回答",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          TestingQuizPage(quizType: QuizType.mentalFatigue),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildTestItem(
                emoji: "🐟",
                title: "摸鱼适配度评估",
                subtitle: "共 3 题 · 点亮星级回答",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          TestingQuizPage(quizType: QuizType.fishAdaptability),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 构建单个测评卡片
  Widget _buildTestItem({
    required String emoji,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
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
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(width: 1.5, color: Colors.black),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 30)),
            ),
            const SizedBox(width: 15),
            // 中间文字
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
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
