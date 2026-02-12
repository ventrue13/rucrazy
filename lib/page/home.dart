import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // 确保导入

import '../module/vent.dart';
import '../module/mental/trend.dart';
import '../module/pets/pets.dart';
import '../module/mystery_box/mystery_box.dart';
import '../module/mental/quiz.dart';
import '../module/bottle/bottle.dart';
import '../module/fortune.dart';
import '../module/mental/check.dart';
import '../data.dart';
import '../model/profile.dart'; // 如有需要可保留

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Supabase 实例
  final _supabase = Supabase.instance.client;

  // 状态数据
  int _crazyValue = 0;
  String _statusText = "读取中...";
  int _points = 0;
  bool _isLoading = true;

  // 个人信息 (新增)
  String _displayName = "CrazyUser";
  String? _avatarUrl;
  String _bio = "让发疯成为一种生活态度";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      // 读取 profiles 表，增加 username, avatar_url, bio 字段
      final data = await _supabase
          .from('profiles')
          .select('points, today_fortune, username, avatar_url, bio')
          .eq('id', userId)
          .single();

      if (mounted) {
        final fortune = data['today_fortune'] as Map<String, dynamic>?;

        setState(() {
          _points = data['points'] ?? 0;
          _displayName = data['username'] ?? "匿名疯子";
          _avatarUrl = data['avatar_url'];
          _bio = data['bio'] ?? "让发疯成为一种生活态度";

          // 解析 JSONB 字段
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
    // 全局背景纯白，符合 Image 1 极简风格
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadUserData,
          color: Colors.black,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. 个人信息区域 (Image 2 Top Style)
                _buildProfileHeader(),
                const SizedBox(height: 24),

                // 2. 精神状态核心卡片 (Image 6 Dark Style)
                _buildMentalStatusCard(),
                const SizedBox(height: 25),

                // 3. 今日活动时间轴 (Image 2 Bottom Style)
                _buildTimelineSection(),
                const SizedBox(height: 25),

                // 4. 底部功能模块 (Image 4/5 Style)
                _buildBottomModules(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 1. 顶部导航栏 (参考 Image 1)
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      title: const Text(
        "CrazyHub",
        style: TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: -0.5,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.black,
            size: 28,
          ),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(
            Icons.mail_outline_rounded,
            color: Colors.black,
            size: 26,
          ),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// 2. 个人信息头部
  Widget _buildProfileHeader() {
    return Row(
      children: [
        // 头像
        Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey.shade200,
            image: _avatarUrl != null
                ? DecorationImage(
                    image: NetworkImage(_avatarUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
            border: Border.all(color: Colors.grey.shade100, width: 1),
          ),
          child: _avatarUrl == null
              ? const Icon(Icons.person, color: Colors.grey)
              : null,
        ),
        const SizedBox(width: 15),
        // 名字与个签
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hi, $_displayName 👋",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _bio,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // 积分胶囊
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F7), // 浅灰背景
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt_rounded, color: Colors.amber, size: 18),
              const SizedBox(width: 4),
              Text(
                "$_points",
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 3. 精神状态大卡片 (核心功能区)
  Widget _buildMentalStatusCard() {
    return GestureDetector(
      onTap: _handleCheckIn, // 点击卡片也可触发
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          // 深色背景，参考 Image 2/6 的高对比度设计
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "当前精神状态",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // 进入趋势详情页的入口按钮
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MentalTrendPage()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Text(
                          "查看趋势",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // 数值显示
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "$_crazyValue",
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10, left: 8),
                  child: Text(
                    "/ 100",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            // 进度条
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _crazyValue / 100.0,
                backgroundColor: Colors.white12,
                color: getCrazyColor(_crazyValue), // 使用 data.dart 中的颜色逻辑
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 20),
            // 底部状态文字与 Check-in 提示
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: getCrazyColor(_crazyValue).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusText,
                    style: TextStyle(
                      color: getCrazyColor(_crazyValue),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                // 显式的检测按钮
                GestureDetector(
                  onTap: _handleCheckIn,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE), // 亮色点缀
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 4. 时间轴列表 (模拟 Image 2 底部)
  Widget _buildTimelineSection() {
    // 这里模拟今日数据，实际对接时可以读取 crazy_events 表
    final List<Map<String, dynamic>> activities = [
      {
        "time": "09:50",
        "title": "点赞了帖子",
        "desc": "《关于我不想上班这件事》",
        "icon": Icons.favorite_rounded,
        "color": Colors.pinkAccent,
      },
      {
        "time": "11:34",
        "title": "心理测评",
        "desc": "完成每日精神状态检测",
        "icon": Icons.assignment_turned_in_rounded,
        "color": Colors.blueAccent,
      },
      {
        "time": "14:00",
        "title": "疯值变化",
        "desc": "数值上升至 85% (高危预警)",
        "icon": Icons.trending_up_rounded,
        "color": Colors.orangeAccent,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB), // 极浅灰背景
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "今日动态",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                "See all",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activities.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final item = activities[index];
              return Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(item['icon'], color: item['color'], size: 20),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['desc'],
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    item['time'],
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// 5. 底部双模块 (Image 4/5 布局)
  Widget _buildBottomModules() {
    return Row(
      children: [
        // 电子宠物模块
        Expanded(
          child: _buildFeatureCard(
            title: "电子宠物",
            subtitle: "小喵饿了",
            icon: Icons.pets_rounded,
            color: const Color(0xFFD1FAE5), // 浅绿
            iconColor: const Color(0xFF059669),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PetsPage()),
            ),
          ),
        ),
        const SizedBox(width: 15),
        // 今日运势模块
        Expanded(
          child: _buildFeatureCard(
            title: "今日运势",
            subtitle: "宜摸鱼",
            icon: Icons.auto_awesome_rounded, // 水晶球替代图标
            color: const Color(0xFFFFE4E6), // 浅粉红
            iconColor: const Color(0xFFE11D48),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FortunePage()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                color: iconColor.withOpacity(0.8),
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: iconColor.withOpacity(0.6),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// --- 逻辑部分 (保留原有功能) ---

  void _handleCheckIn() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final data = await _supabase
          .from('profiles')
          .select('last_consult_at')
          .eq('id', userId)
          .single();

      if (data['last_consult_at'] != null) {
        DateTime lastDate = DateTime.parse(data['last_consult_at']);
        DateTime now = DateTime.now();

        if (lastDate.year == now.year &&
            lastDate.month == now.month &&
            lastDate.day == now.day) {
          if (!mounted) return;
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: Colors.white,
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

    if (wantProTest) {
      final proScore = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const QuizPage(quizType: QuizType.mentalFatigue),
        ),
      );
      if (proScore != null && proScore is int) finalValue = proScore;
    }

    final newText = getCrazyText(finalValue);
    final String nowIso = DateTime.now().toIso8601String();

    await updateCrazyStats(finalValue, newText);
    await _supabase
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
