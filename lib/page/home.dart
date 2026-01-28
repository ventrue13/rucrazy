import 'package:flutter/material.dart';

import '../module/vent.dart';
import '../module/mental/trend.dart';
import '../module/pets.dart';
import '../module/mystery_box/mystery_box.dart';
import '../module/mental/quiz.dart';
import '../module/bottle/bottle.dart';
import '../module/fortune.dart';
import '../module/mental/check.dart';
import '../data.dart';
import '../model/profile.dart';

/// HomePage: The first interface after logging into the application.
///
/// From top to bottom it contains:
/// - Header with title and points
/// - Mental status card (Am I Crazy? button, Mental history)
/// - Grid menu (Tree hole, Vent, Pets, Mystery box)
/// - Daily fortune button
class HomePage extends StatefulWidget {
  final VoidCallback? onOpenTreehole;
  const HomePage({super.key, this.onOpenTreehole});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _crazyValue = 0;
  String _statusText = "正在读取精神状态...";
  int _points = 0; // Corresponds to profiles.points [cite: 11]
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

      // Read data from profiles table [cite: 11]
      final data = await supabase
          .from('profiles')
          .select('points, today_fortune')
          .eq('id', userId)
          .single();

      if (mounted) {
        final fortune = data['today_fortune'] as Map<String, dynamic>?;

        setState(() {
          _points = data['points'] ?? 0;
          // Parse JSONB field [cite: 11]
          _crazyValue = fortune?['score'] ?? 0;
          _statusText = fortune?['text'] ?? "尚未测试";
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Failed to load user data: $e");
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

  /// 1. Top Header
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(width: 2),
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt, color: Colors.orange, size: 20),
              const SizedBox(width: 4),
              Text(
                "$_points",
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 2. Mental Status Card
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
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MentalTrendPage(),
                    ),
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

  /// 3. Grid Menu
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
          title: "漂流瓶",
          sub: "DRIFT BOTTLE",
          subColor: const Color(0xFF60A5FA),
          icon: Icons.chat_bubble_outline_rounded,
          iconColor: const Color(0xFF60A5FA),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BottlePage()),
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

  /// 4. Daily Fortune Button
  Widget _buildFortuneCard() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const FortunePage()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF9F43),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2.5),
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
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    // Check if the user has already tested today
    try {
      final data = await supabase
          .from('profiles')
          .select('last_consult_at') // Assume this column exists to record time
          .eq('id', userId)
          .single();

      if (data['last_consult_at'] != null) {
        DateTime lastDate = DateTime.parse(data['last_consult_at']);
        DateTime now = DateTime.now();

        // If it's the same day, show dialog and return
        if (lastDate.year == now.year &&
            lastDate.month == now.month &&
            lastDate.day == now.day) {
          if (!mounted) return;
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text(
                "今日已达上限",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: const Text("你今天已经疯过了，明天再来检测吧！"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "好的",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
          );
          return;
        }
      }
    } catch (e) {
      debugPrint("Check-in validation failed: $e");
    }

    // 1. Enter preliminary assessment
    if (!mounted) return;
    final checkInResult = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const MentalCheckPage(),
        fullscreenDialog: true,
      ),
    );

    if (checkInResult == null || !mounted) return;

    final int preVal = checkInResult['val'];
    final bool wantProTest = checkInResult['wantProTest'] ?? false;
    int finalValue = preVal;

    // 2. Handle Professional Test if requested
    if (wantProTest) {
      final proScore = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const QuizPage(quizType: QuizType.mentalFatigue),
        ),
      );

      if (proScore != null && proScore is int) {
        finalValue = proScore;
      }
    }

    // 3. Update stats and last_consult_at time
    final newText = getCrazyText(finalValue);
    final String nowIso = DateTime.now().toIso8601String();

    await updateCrazyStats(finalValue, newText);
    await supabase
        .from('profiles')
        .update({'last_consult_at': nowIso})
        .eq('id', userId);

    setState(() {
      _crazyValue = finalValue;
      _statusText = newText;
    });

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => CrazyResultDialog(finalValue: _crazyValue),
    );
  }
}
