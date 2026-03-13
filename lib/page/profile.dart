import 'package:flutter/material.dart';

import '../widgets/crazy_ui.dart';
import '../services/auth.dart';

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
    final user = AuthService.currentUser;
    if (user == null) throw Exception("未登录");

    final data = await AuthService.getProfile(user.id);
    if (data == null) throw Exception("获取 Profile 失败");

    return data;
  }

  // 退出登录
  Future<void> _handleLogout() async {
    try {
      await AuthService.signOut();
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
      backgroundColor: const Color(0xFFF9FAFB),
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

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        // 1. 头像区域
                        _buildAvatarSection(username),
                        const SizedBox(height: 20),

                        // 2. 昵称与标签
                        Text(
                          username,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            bio,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CrazyBadge(
                              label: "Lv.$level 发疯家",
                              color: const Color(0xFFD97706),
                            ),
                            const SizedBox(width: 8),
                            _buildGenderBadge(gender),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // 3. 数据统计区域
                        Row(
                          children: [
                            Expanded(child: _buildStatBox("0", "粉丝")),
                            const SizedBox(width: 8),
                            Expanded(child: _buildStatBox("0", "关注")),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatBox(points.toString(), "疯点"),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _buildStatBox("0", "赞/收藏")),
                            const SizedBox(width: 8),
                            Expanded(child: _buildStatBox("0", "浏览记录")),
                            const SizedBox(width: 8),
                            Expanded(child: _buildStatBox("0", "草稿箱")),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // 4. 功能列表
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "账号设置",
                            style: TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildListTile(
                          Icons.edit_note_rounded,
                          "编辑资料",
                          "修改昵称、头像与签名",
                          const Color(0xFFF3E8FF),
                          onTap: () {},
                        ),
                        const SizedBox(height: 12),
                        _buildListTile(
                          Icons.history_rounded,
                          "我的动态",
                          "查看历史发布记录",
                          const Color(0xFFE0F2FE),
                          onTap: () {},
                        ),
                        const SizedBox(height: 12),
                        _buildListTile(
                          Icons.settings_outlined,
                          "偏好设置",
                          "隐私与应用设置",
                          const Color(0xFFF0FDF4),
                          onTap: () => _showSettings(context),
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

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "设置",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildListTile(
              Icons.no_accounts_outlined,
              "注销账号",
              "永久删除账号及所有数据",
              const Color(0xFFFEE2E2),
              onTap: () => _handleDeleteAccount(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("确认注销？"),
        content: const Text("此操作不可逆，所有数据将被永久删除。"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("确认注销", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final success = await AuthService.deleteAccount();
        if (success) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("账号已注销")));
          }
        } else {
          throw Exception("删除失败");
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("注销失败: $e")));
        }
      }
    }
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CrazyIconButton(
            icon: Icons.arrow_back_ios_new,
            bgColor: Colors.white,
            onTap: () => widget.onBack(),
            size: 20,
          ),
          const Text(
            "疯友档案",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          CrazyIconButton(
            icon: Icons.logout_rounded,
            onTap: _handleLogout,
            bgColor: const Color(0xFFFEE2E2),
            iconColor: const Color(0xFFEF4444),
            size: 22,
          ),
        ],
      ),
    );
  }

  // 头像显示逻辑
  Widget _buildAvatarSection(String username) {
    return CrazyAvatar(fallbackText: username, size: 100, borderRadius: 50);
  }

  Widget _buildGenderBadge(String gender) {
    String label;
    Color color;
    switch (gender) {
      case 'male':
        label = "♂ 男";
        color = const Color(0xFF2563EB);
        break;
      case 'female':
        label = "♀ 女";
        color = const Color(0xFFDB2777);
        break;
      default:
        label = "👽 神秘生物";
        color = const Color(0xFF7C3AED);
    }
    return CrazyBadge(label: label, color: color);
  }

  Widget _buildStatBox(String value, String label) {
    return CrazyCard(
      borderRadius: 16,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
              fontSize: 12,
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
    return CrazyCard(
      onTap: onTap,
      borderRadius: 16,
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: Colors.black87),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF111827),
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: Color(0xFFD1D5DB),
          ),
        ],
      ),
    );
  }

  // Remove unused _buildSquareBtn
}
