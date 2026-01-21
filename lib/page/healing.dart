import 'package:flutter/material.dart';

import '../module/counseling/counseling.dart';
import '../module/meditation.dart';
import '../module/pets.dart';
import '../module/assessment/assessment.dart';

class HealingSpacePage extends StatelessWidget {
  const HealingSpacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 背景色采用全站统一的浅米黄色
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              // 1. 顶部标题栏
              _buildHeader(),
              const SizedBox(height: 40),
              // 2. 功能网格布局
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2, // 两列布局
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 25,
                  childAspectRatio: 0.85, // 调整卡片的长宽比
                  children: [
                    _buildHealingCard(
                      title: "心理咨询",
                      desc: "真人专家 · 线上线下",
                      emoji: "👩‍⚕️",
                      bgColor: const Color(0xFFF6FFED), // 浅绿色
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CounselingPage(),
                          ),
                        );
                      },
                    ),
                    _buildHealingCard(
                      title: "电子宠物",
                      desc: "发疯小鸡与卡皮巴拉",
                      emoji: "🐹",
                      bgColor: const Color(0xFFFFF7E6), // 浅橙色
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PetsPage(),
                          ),
                        );
                      },
                    ),
                    _buildHealingCard(
                      title: "放松冥想",
                      desc: "白噪音 · 沉浸呼吸",
                      emoji: "🧘‍♀️",
                      bgColor: const Color(0xFFE6F7FF), // 浅蓝色
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MeditationPage(),
                          ),
                        );
                      },
                    ),
                    _buildHealingCard(
                      title: "心理测评",
                      desc: "专业测评 · 结果分析",
                      emoji: "🧠",
                      bgColor: const Color(0xFFFEE6E6), // 浅红色
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AssessmentPage(),
                          ),
                        );
                      },
                    ),
                    // 敬请期待卡片 (虚线边框效果)
                    _buildComingSoonCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 顶部标题组件
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "发现",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(width: 10),
            const Text("🍀", style: TextStyle(fontSize: 32)),
          ],
        ),
        // 标题下方的绿色装饰条
        Container(
          margin: const EdgeInsets.only(top: 4),
          height: 8,
          width: 160,
          decoration: BoxDecoration(
            color: const Color(0xFF4ADE80).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }

  // 通用功能卡片组件 (还原 image_88774c 风格)
  Widget _buildHealingCard({
    required String title,
    required String desc,
    required String emoji,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(width: 3.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(
              offset: Offset(8, 8), // 硬阴影偏移
              color: Colors.black,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 内部 Emoji 圆角框
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(width: 2.5, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(4, 4), color: Colors.black),
                ],
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 40)),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // “敬请期待”卡片 (虚线边框模拟)
  Widget _buildComingSoonCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(35),
        // 模拟图中的灰色虚线边框效果
        border: Border.all(
          width: 2.5,
          color: Colors.grey.shade300,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Text(
          "敬请期待",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
