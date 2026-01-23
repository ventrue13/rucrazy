import 'package:flutter/material.dart';

import '../module/vent.dart';
import '../module/mental/trend.dart';
import '../module/pets.dart';
import '../module/mystery_box/mystery_box.dart';
import '../module/treehole/treehole.dart';
import '../module/mental/quiz.dart';
import '../module/fortune.dart';
import '../module/mental/check.dart';
import '../data.dart';
import '../model/profile.dart';

/// 首页：登入应用后的第一个界面。
///
/// 从上到下依次包含
/// - 顶部标题栏
/// - 精神状态卡片（包含按钮：我疯了吗、精神状态历史）
/// - 功能列表（包含按钮：树洞、受气包、电子宠物、精神盲盒）
/// - 今日运势按钮
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 修改 1: 初始状态设为默认值或加载中状态
  int _crazyValue = 0;
  String _statusText = "正在读取精神状态...";
  int _points = 0; // 对应 profiles.points [cite: 11]
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      // 从 profiles 表读取数据 [cite: 11]
      final data = await supabase
          .from('profiles')
          .select('level, today_fortune')
          .eq('id', userId)
          .single();

      if (mounted) {
        final fortune = data['today_fortune'] as Map<String, dynamic>?;

        setState(() {
          _points = data['level'] ?? 0;
          // 解析 JSONB 字段 [cite: 11]
          _crazyValue = fortune?['score'] ?? 0;
          _statusText = fortune?['text'] ?? "尚未测试";
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("加载用户数据失败: $e");
      if (mounted) setState(() => _isLoading = false);
    }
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
              // 1. 顶部标题栏
              _buildHeader(),
              const SizedBox(height: 25),
              // 2. 精神状态卡片
              _buildStatusCard(),
              const SizedBox(height: 25),
              // 3. 功能列表
              _buildGridMenu(),
              const SizedBox(height: 20),
              // 4. 今日运势按钮
              _buildFortuneCard(),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. 顶部标题栏
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // 1. 左上角小字
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "CRAZY HUB",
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
        // 2. 右上角积分显示
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(width: 2),
            // boxShadow: const [
            //   BoxShadow(offset: Offset(2, 2), color: Colors.black),
            // ],
          ),
          child: Row(
            children: [
              Icon(Icons.bolt, color: Colors.orange, size: 20),
              SizedBox(width: 4),
              Text(
                "$_points",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 2. 精神状态卡片
  Widget _buildStatusCard() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final progressColor = getCrazyColor(_crazyValue);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(width: 2.5),
        // boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1-2. 上方栏
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 1. 左上小字: 精神状态报告; 没疯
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
              // 2. 右上图标按钮: 精神状态历史
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MentalTrendPage()),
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
          // 3. 疯值指数文字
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
          // 4. 疯值指数进度条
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
          // 5. 我疯了吗按钮
          GestureDetector(
            onTap: _handleCheckIn,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD54F),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(width: 2.5),
                // boxShadow: const [
                //   BoxShadow(offset: Offset(0, 4), color: Colors.black),
                // ],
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

  /// 3. 功能列表网格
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
              MaterialPageRoute(builder: (context) => const TreeholePage()),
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
              MaterialPageRoute(builder: (context) => const MysteryBoxPage()),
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
          // boxShadow: const [
          //   BoxShadow(offset: Offset(4, 4), color: Colors.black),
          // ],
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

  /// 4. 今日运势按钮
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
          // boxShadow: const [
          //   BoxShadow(offset: Offset(4, 4), color: Colors.black),
          // ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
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

  /// Handler for the "Am I Crazy?" button
  void _handleCheckIn() async {
    // 1. Enter preliminary assessment (Navigates to MentalCheckPage)
    // The dialog asking for professional assessment now pops up inside MentalCheckPage
    final checkInResult = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const MentalCheckPage(),
        fullscreenDialog: true,
      ),
    );

    // 2. Handle the result from the assessment page
    if (checkInResult == null || !mounted) return;

    // Extract preliminary value and user's choice for professional test
    final int preVal = checkInResult['val'];
    final bool wantProTest = checkInResult['wantProTest'] ?? false;

    // 3. If user wants professional test, jump to QuizPage
    if (wantProTest) {
      if (!mounted) return;
      final proScore = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const QuizPage(quizType: QuizType.mentalFatigue),
        ),
      );

      // If user finished the quiz, update with the professional score
      if (proScore != null && proScore is int) {
        final newText = getCrazyText(proScore);
        await updateCrazyStats(proScore, newText);

        setState(() {
          _crazyValue = proScore;
          _statusText = newText;
        });

        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) => CrazyResultDialog(finalValue: _crazyValue),
        );
        return; // Exit after pro assessment
      }
    }

    // 4. If user chose "Direct View" or cancelled pro test, use preliminary result
    final preText = getCrazyText(preVal);
    await updateCrazyStats(preVal, preText);

    setState(() {
      _crazyValue = preVal;
      _statusText = preText;
    });

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => CrazyResultDialog(finalValue: _crazyValue),
    );
  }
}
