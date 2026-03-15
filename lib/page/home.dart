import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../module/mental/check_in.dart';
import '../module/mental/trend.dart';
import '../module/pets/pets.dart';
import '../module/fortune.dart';
import '../module/mental/check.dart';
import '../widgets/crazy_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _supabase = Supabase.instance.client;

  int _crazyValue = 0;
  String _statusText = "读取中...";
  int _points = 0;
  bool _isLoading = true;

  String _displayName = "CrazyUser";
  String? _avatarUrl;
  String _bio = "让发疯成为一种生活态度";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  final GlobalKey<CheckInModuleState> _checkInKey = GlobalKey<CheckInModuleState>();

  Future<void> _loadUserData() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final data = await _supabase
          .from('profiles')
          .select('points, today_fortune, username, avatar_url, bio')
          .eq('id', userId)
          .single();

      // Load today's check-in data to sync crazy value
      final today = DateTime.now().toIso8601String().split('T')[0];
      final checkInData = await _supabase
          .from('check_ins')
          .select('crazy_value, tag')
          .eq('user_id', userId)
          .eq('check_in_date', today)
          .maybeSingle();

      if (mounted) {
        final fortune = data['today_fortune'] as Map<String, dynamic>?;

        setState(() {
          _points = data['points'] ?? 0;
          _displayName = data['username'] ?? "匿名疯子";
          _avatarUrl = data['avatar_url'];
          _bio = data['bio'] ?? "让发疯成为一种生活态度";
          
          if (checkInData != null) {
            _crazyValue = checkInData['crazy_value'] ?? 0;
            _statusText = checkInData['tag'] ?? "已打卡";
          } else {
            _crazyValue = fortune?['score'] ?? 0;
            _statusText = fortune?['text'] ?? "尚未测试";
          }
          
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Failed to load user data: $e");
      debugPrint("Is Loading: $_isLoading");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                _buildProfileHeader(),
                const SizedBox(height: 24),
                _buildMentalStatusCard(),
                const SizedBox(height: 25),
                _buildTimelineSection(),
                const SizedBox(height: 25),
                _buildBottomModules(),
                const SizedBox(height: 40),
                // Hidden module to handle state
                Offstage(
                  child: CheckInModule(
                    key: _checkInKey,
                    onCheckInSuccess: _loadUserData,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
          fontWeight: FontWeight.w600,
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

  Widget _buildProfileHeader() {
    return Row(
      children: [
        CrazyAvatar(avatarUrl: _avatarUrl, size: 55, borderRadius: 27.5),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hi, $_displayName 👋",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _bio,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt_rounded, color: Colors.amber, size: 18),
              const SizedBox(width: 4),
              Text(
                "$_points",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMentalStatusCard() {
    return GestureDetector(
      onTap: _handleCheckIn,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(32),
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
                      "当前精神状态",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: getCrazyColor(_crazyValue).withValues(alpha: .2),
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
                  ],
                ),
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
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "$_crazyValue",
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10, left: 8),
                  child: Text(
                    "/ 100",
                    style: TextStyle(color: Colors.white38, fontSize: 16),
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.add_circle_outline,
                  color: Colors.white70,
                  size: 32,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _crazyValue / 100.0,
                backgroundColor: Colors.white12,
                color: getCrazyColor(_crazyValue),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineSection() {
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
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "今日动态",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Icon(Icons.more_horiz, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 16),
          ...activities.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Icon(item['icon'], color: item['color'], size: 20),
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
                        Text(
                          item['desc'],
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    item['time'],
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomModules() {
    return Row(
      children: [
        Expanded(
          child: _buildFeatureCard(
            "电子宠物",
            "小喵饿了",
            Icons.pets_rounded,
            const Color(0xFFD1FAE5),
            const Color(0xFF059669),
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PetsPage()),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buildFeatureCard(
            "今日运势",
            "宜摸鱼",
            Icons.auto_awesome_rounded,
            const Color(0xFFFFE4E6),
            const Color(0xFFE11D48),
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FortunePage()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    Color iconColor,
    VoidCallback onTap,
  ) {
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
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                color: iconColor,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: iconColor.withValues(alpha: 0.6),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleCheckIn() async {
    _checkInKey.currentState?.showCheckInDialog(context);
  }
}
