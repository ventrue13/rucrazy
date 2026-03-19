import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../module/mental/check_in.dart';
import '../module/mental/trend.dart';
import '../module/pets/pets.dart';
import '../module/fortune.dart';
import '../module/mental/check.dart';
import '../module/meditation.dart';
import '../widgets/crazy_ui.dart';
import '../utils/crazy_calculator.dart';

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

  String _displayName = "CrazyUser";
  String? _avatarUrl;
  String _bio = "让发疯成为一种生活态度";
  String? _statusTextStatus;
  String? _statusImageStatus;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  final GlobalKey<CheckInModuleState> _checkInKey =
      GlobalKey<CheckInModuleState>();

  Future<void> _loadUserData() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final data = await _supabase
          .from('profiles')
          .select(
            'points, today_fortune, username, avatar_url, bio, status_text, status_image',
          )
          .eq('id', userId)
          .single();

      // 使用封装的计算器计算蜂值指数
      final crazyValue = await CrazyCalculator.calculateCrazyValue(userId);
      final statusText = CrazyCalculator.getStatusText(crazyValue);

      if (mounted) {
        setState(() {
          _points = data['points'] ?? 0;
          _displayName = data['username'] ?? "匿名疯子";
          _avatarUrl = data['avatar_url'];
          _bio = data['bio'] ?? "让发疯成为一种生活态度";
          _statusTextStatus = data['status_text'];
          _statusImageStatus = data['status_image'];
          _crazyValue = crazyValue;
          _statusText = statusText;
        });
      }
    } catch (e) {
      debugPrint("Failed to load user data: $e");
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
        GestureDetector(
          onTap: () => _showStatusDetail(context, {
            'username': _displayName,
            'avatar_url': _avatarUrl,
            'status_text': _statusTextStatus,
            'status_image': _statusImageStatus,
            'crazy_value': _crazyValue,
          }),
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              CrazyAvatar(avatarUrl: _avatarUrl, size: 55, borderRadius: 27.5),
              if (_statusTextStatus != null && _statusTextStatus!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mood_rounded,
                    size: 12,
                    color: Colors.black,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "Hi, $_displayName 👋",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_statusTextStatus != null &&
                      _statusTextStatus!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _statusTextStatus!,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                ],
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

  void _showStatusDetail(BuildContext context, Map<String, dynamic> user) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "StatusDetail",
      pageBuilder: (context, anim1, anim2) {
        return Scaffold(
          backgroundColor: Colors.black87,
          body: Stack(
            children: [
              // 状态照片背景
              if (user['status_image'] != null &&
                  user['status_image']!.isNotEmpty)
                Positioned.fill(
                  child: Image.network(
                    user['status_image'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(),
                  ),
                ),
              // 渐变蒙层
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.3),
                        Colors.black.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                ),
              ),
              // 内容
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 28,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),

                      const Spacer(),
                      Row(
                        children: [
                          CrazyAvatar(
                            avatarUrl: user['avatar_url'],
                            size: 64,
                            borderRadius: 32,
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user['username'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (user['status_text'] != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    user['status_text'],
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        "今日发疯足迹",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // 动态加载该用户的今日打卡
                      Expanded(
                        child: FutureBuilder<List<dynamic>>(
                          future: _supabase
                              .from('check_ins')
                              .select('tag, reason, created_at, images')
                              .eq('user_id', _supabase.auth.currentUser!.id)
                              .eq(
                                'check_in_date',
                                DateTime.now().toIso8601String().split('T')[0],
                              )
                              .order('created_at', ascending: false),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const SizedBox();
                            final checkIns = snapshot.data!;
                            if (checkIns.isEmpty) {
                              return const Text(
                                "这人今天还没发过疯...",
                                style: TextStyle(color: Colors.white38),
                              );
                            }
                            return ListView.builder(
                              itemCount: checkIns.length,
                              itemBuilder: (context, index) {
                                final item = checkIns[index];
                                final List tags = item['tag'] ?? [];
                                final List images = item['images'] ?? [];
                                final String time = DateTime.parse(
                                  item['created_at'],
                                ).toLocal().toString().substring(11, 16);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        time,
                                        style: const TextStyle(
                                          color: Colors.white38,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Wrap(
                                              spacing: 8,
                                              children: tags
                                                  .map(
                                                    (t) => Text(
                                                      "#$t",
                                                      style: const TextStyle(
                                                        color: Colors.amber,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                            ),
                                            if (item['reason'] != null &&
                                                item['reason'].isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 4,
                                                ),
                                                child: Text(
                                                  item['reason'],
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                            if (images.isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 10,
                                                ),
                                                child: Wrap(
                                                  spacing: 8,
                                                  runSpacing: 8,
                                                  children: images
                                                      .map(
                                                        (img) => ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                          child: Image.network(
                                                            img.toString(),
                                                            width: 80,
                                                            height: 80,
                                                            fit: BoxFit.cover,
                                                          ),
                                                        ),
                                                      )
                                                      .toList(),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
    return Column(
      children: [
        Row(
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
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                "放松冥想",
                "呼吸与平静",
                Icons.spa_rounded,
                const Color(0xFFE0F2FE),
                const Color(0xFF0284C7),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MeditationPage()),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildFeatureCard(
                "心理测评",
                "探索内心",
                Icons.psychology_rounded,
                const Color(0xFFF3E8FF),
                const Color(0xFF9333EA),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssessmentPage()),
                ),
              ),
            ),
          ],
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
