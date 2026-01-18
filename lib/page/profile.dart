import 'package:flutter/material.dart';

import '../data.dart'; // 确保这里引用了你的 supabase 实例

class ProfilePage extends StatefulWidget {
  final VoidCallback onBack;
  const ProfilePage({super.key, required this.onBack});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // 缓存用户信息 Future
  late Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchProfile();
  }

  Future<Map<String, dynamic>> _fetchProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception("未登录");

    final data = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return data;
  }

  // 退出登录
  Future<void> _handleLogout() async {
    try {
      await supabase.auth.signOut();
      // main.dart 的 StreamBuilder 会自动感知并处理跳转，这里无需手动 push
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("退出失败: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildAppBar(context),
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _profileFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("加载失败: ${snapshot.error}"));
                  }

                  final profile = snapshot.data!;
                  final username = profile['username'] ?? '无名疯友';
                  final bio = profile['bio'] ?? '这家伙很懒，什么也没留下';
                  final points = profile['points'] ?? 0;
                  final level = profile['level'] ?? 1;
                  final gender = profile['gender'] ?? 'other';
                  // 这里假设数据库 stats 字段存的是 JSON，如果没有则用默认值
                  // 你可以根据实际数据库结构调整 stats 的获取方式
                  // final stats = profile['stats_post_count'] ?? 0;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        // 1. 头像区域
                        _buildAvatarSection(username),
                        const SizedBox(height: 25),

                        // 2. 昵称与标签
                        Text(
                          username,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildBadge(
                              "Lv.$level 发疯家",
                              const Color(0xFFFDE047),
                            ),
                            const SizedBox(width: 12),
                            _buildGenderBadge(gender),
                          ],
                        ),
                        const SizedBox(height: 40),

                        // 3. 数据统计方块
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStatBox(points.toString(), "疯点"), // 积分
                            _buildStatBox("0", "蛐蛐"), // 暂无真实数据
                            _buildStatBox("0", "海藏"), // 暂无真实数据
                          ],
                        ),
                        const SizedBox(height: 40),

                        // 4. 历史记录列表
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "账号设置",
                            style: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        _buildListTile(
                          Icons.edit_note_rounded,
                          "编辑资料",
                          "修改昵称、头像与签名",
                          const Color(0xFFF3E8FF),
                          onTap: () {
                            // TODO: 跳转到编辑页
                          },
                        ),
                        const SizedBox(height: 20),
                        _buildListTile(
                          Icons.history_rounded,
                          "我的动态",
                          "查看历史发布记录",
                          const Color(0xFFE0F2FE),
                          onTap: () {},
                        ),
                        const SizedBox(height: 20),
                        _buildListTile(
                          Icons.settings_outlined,
                          "偏好设置",
                          "",
                          const Color(0xFFF0FDF4),
                          onTap: () {},
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSquareBtn(Icons.arrow_back_ios_new, () => widget.onBack()),
          const Text(
            "疯友档案",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          _buildSquareBtn(
            Icons.logout_rounded,
            _handleLogout, // 绑定退出逻辑
            bgColor: const Color(0xFFF87171),
            iconColor: Colors.white,
          ),
        ],
      ),
    );
  }

  // 头像显示逻辑：有头像显示头像，没有显示首字母
  Widget _buildAvatarSection(String username) {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(width: 4, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
      ),
      child: Center(
        child: Text(
          username.isNotEmpty ? username[0].toUpperCase() : "?",
          style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildGenderBadge(String gender) {
    String label;
    Color color;
    switch (gender) {
      case 'male':
        label = "♂ 男";
        color = const Color(0xFF93C5FD);
        break;
      case 'female':
        label = "♀ 女";
        color = const Color(0xFFF9A8D4);
        break;
      default:
        label = "👽 神秘生物";
        color = const Color(0xFFD8B4FE);
    }
    return _buildBadge(label, color);
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 2.5, color: Colors.black),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
      ),
    );
  }

  Widget _buildStatBox(String value, String label) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(width: 3, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(
    IconData icon,
    String title,
    String subtitle,
    Color iconBg, {
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(width: 2, color: Colors.black),
              ),
              child: Icon(icon, size: 22, color: Colors.black),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSquareBtn(
    IconData icon,
    VoidCallback onTap, {
    Color bgColor = Colors.white,
    Color iconColor = Colors.black,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 2.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(2, 2), color: Colors.black),
          ],
        ),
        child: Icon(icon, size: 22, color: iconColor),
      ),
    );
  }
}
