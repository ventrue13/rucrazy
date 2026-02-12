import 'package:flutter/material.dart';

import '../module/counseling/counseling.dart';
import '../module/meditation.dart';
import '../module/pets/pets.dart';
import '../module/mental/assessment.dart';

class HealingSpacePage extends StatelessWidget {
  const HealingSpacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // 1. 参照图片中的浅橙/米色渐变背景
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF2E0), // 顶部淡橙色
              Color(0xFFFDFDF0), // 底部米白色
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // 返回按钮与顶部工具 (参考图片顶部)
                _buildTopBar(context),
                const SizedBox(height: 30),
                // 2. 标题栏
                _buildHeader(),
                const SizedBox(height: 30),
                // 3. 功能网格布局
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.82,
                    children: [
                      _buildHealingCard(
                        context,
                        title: "心理咨询",
                        desc: "57,820 人坚持", // 仿照图片中的描述风格
                        emoji: "👩‍⚕️",
                        iconColor: const Color(0xFFE8F5E9),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CounselingPage(),
                          ),
                        ),
                      ),
                      _buildHealingCard(
                        context,
                        title: "电子宠物",
                        desc: "23,113 人坚持",
                        emoji: "🐹",
                        iconColor: const Color(0xFFFFF3E0),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PetsPage(),
                          ),
                        ),
                      ),
                      _buildHealingCard(
                        context,
                        title: "放松冥想",
                        desc: "44,658 人坚持",
                        emoji: "🧘‍♀️",
                        iconColor: const Color(0xFFE1F5FE),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MeditationPage(),
                          ),
                        ),
                      ),
                      _buildHealingCard(
                        context,
                        title: "心理测评",
                        desc: "19,525 人坚持",
                        emoji: "🧠",
                        iconColor: const Color(0xFFFFEBEE),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AssessmentPage(),
                          ),
                        ),
                      ),
                      _buildComingSoonCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 顶部操作栏
  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        IconButton(
          icon: const Icon(Icons.history_toggle_off_rounded, size: 24),
          onPressed: () {},
        ),
      ],
    );
  }

  // 标题组件：改为图片中的“年度目标”风格
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "发现空间",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D2D2D),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB74D),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "2026",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "Explore Your Inner Peace",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // 修改后的功能卡片：去除黑边，改为圆润阴影风
  Widget _buildHealingCard(
    BuildContext context, {
    required String title,
    required String desc,
    required String emoji,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24), // 更圆润的角
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              desc,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
            ),
            const Spacer(),
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle, // 改为圆形背景更符合柔和风格
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 40)),
              ),
            ),
            const Spacer(),
            // 模仿图片底部的“点击目标”标签
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                "进入空间",
                style: TextStyle(
                  color: Color(0xFFFBC02D),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // “敬请期待”卡片
  Widget _buildComingSoonCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          width: 1.5,
          color: Colors.grey.shade200,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Text(
          "敬请期待",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
