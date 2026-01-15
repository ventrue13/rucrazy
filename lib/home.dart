import 'package:flutter/material.dart';
import 'package:mad/pages/angry.dart';
import 'package:mad/pages/crazy_trend.dart';
import 'package:mad/pages/pets.dart';
import 'package:mad/pages/surprise.dart';
import 'package:mad/pages/treehole.dart';

import 'pages/quiz.dart';
import 'pages/fortune.dart';
import 'pages/crazy_state.dart';

class HomePage extends StatefulWidget {
  final Function(int)? onNavigate;
  const HomePage({super.key, this.onNavigate});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _crazyValue = 68;
  String _statusText = "表面没疯内心已炸";

  // --- 核心流程 ---
  void _handleCheckIn() async {
    // 1. 目测 (Bottom Sheet)
    final checkInResult = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const CrazyCheckInPage(),
        fullscreenDialog: true,
      ),
    );

    if (checkInResult == null) return;

    // 2. 更新目测结果
    setState(() {
      _crazyValue = checkInResult['val'];
      _statusText = checkInResult['text']; // 这里使用目测选的文案
    });

    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 300));

    // 3. 询问是否专业测试 (Dialog)
    final bool? wantProTest = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ProAssessmentDialog(),
    );

    if (wantProTest == true) {
      if (!mounted) return;
      // 4. 跳转测试页，等待返回分数
      final proScore = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const TestingQuizPage(quizType: QuizType.mentalFatigue),
        ),
      );

      // 如果 proScore 为 null，说明用户中途点了返回键，没有做完
      if (proScore == null) return;

      if (proScore is int) {
        setState(() {
          _crazyValue = proScore;
          // ⚠️ 重点：根据算出来的分数，动态获取匹配的文案，而不是写死
          _statusText = getCrazyText(proScore);
        });
      }
    } else if (wantProTest == null) {
      // 用户点了遮罩层取消，直接结束，不弹结果
      return;
    }

    // 5. 只有在 (选了直接查看) OR (做完了测试) 时，才弹最终结果
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => CrazyResultDialog(finalValue: _crazyValue),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF5),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 25),
              _buildStatusCard(),
              const SizedBox(height: 25),
              _buildGridMenu(),
              const SizedBox(height: 20),
              _buildFortuneCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "CRAZY HUB V3.6",
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: 4),
            Text(
              "今天，您疯了么? 🤪",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(width: 2),
            boxShadow: const [
              BoxShadow(offset: Offset(2, 2), color: Colors.black),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.bolt, color: Colors.orange, size: 20),
              SizedBox(width: 4),
              Text(
                "250",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    final progressColor = getCrazyColor(_crazyValue);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(width: 2.5),
        boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "精神状态报告",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              // 增加了点击反馈
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CrazyTrendPage()),
                  );
                },
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(width: 2),
                  ),
                  child: const Icon(Icons.show_chart_rounded, size: 28),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "$_crazyValue%",
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                "疯值指数",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _crazyValue / 100.0,
              backgroundColor: Colors.grey.shade200,
              color: progressColor,
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 25),
          GestureDetector(
            onTap: _handleCheckIn,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD54F),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(width: 2.5),
                boxShadow: const [
                  BoxShadow(offset: Offset(0, 4), color: Colors.black),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "我疯了吗？",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(width: 5),
                  Icon(Icons.bolt, color: Colors.black, size: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridMenu() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.15,
      children: [
        _buildMenuCard(
          title: "树洞",
          sub: "TREE HOLE",
          subColor: const Color(0xFF60A5FA),
          icon: Icons.chat_bubble_outline_rounded,
          iconColor: const Color(0xFF60A5FA),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TreeHolePage()),
            );
          },
        ),
        _buildMenuCard(
          title: "受气包",
          sub: "RELEASE",
          subColor: const Color(0xFFF87171),
          icon: Icons.delete_outline_rounded,
          iconColor: const Color(0xFFF87171),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const VentPage()),
            );
          },
        ),
        _buildMenuCard(
          title: "电子宠物",
          sub: "COMPANION",
          subColor: const Color(0xFF4ADE80),
          icon: Icons.pets_outlined,
          iconColor: const Color(0xFF4ADE80),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PetsPage()),
            );
          },
        ),
        _buildMenuCard(
          title: "精神盲盒",
          sub: "SURPRISE",
          subColor: const Color(0xFFC084FC),
          icon: Icons.card_giftcard_rounded,
          iconColor: const Color(0xFFC084FC),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BlindBoxPage()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String sub,
    required Color subColor,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2.5),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: iconColor, size: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sub,
                  style: TextStyle(
                    color: subColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFortuneCard() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => FortunePage()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF9F43),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2.5),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: const Text("🔮", style: TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 15),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "今日运势",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
                SizedBox(height: 2),
                Text(
                  "测测今日摸鱼成功率",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.black, size: 30),
          ],
        ),
      ),
    );
  }
}
