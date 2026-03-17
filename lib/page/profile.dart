import 'package:flutter/material.dart';
import '../widgets/crazy_ui.dart';
import '../services/auth.dart';
import '../services/social.dart';
import '../module/treehole/detail.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> profile;
  const EditProfilePage({super.key, required this.profile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  late TextEditingController _phoneController;
  late TextEditingController _customIdController;
  String _gender = 'other';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: widget.profile['username'],
    );
    _bioController = TextEditingController(text: widget.profile['bio']);
    _phoneController = TextEditingController(text: widget.profile['phone']);
    _customIdController = TextEditingController(
      text: widget.profile['custom_id'],
    );
    _gender = widget.profile['gender'] ?? 'other';
  }

  Future<void> _handleSave() async {
    setState(() => _saving = true);

    final res = await AuthService.updateProfile(
      username: _usernameController.text.trim(),
      bio: _bioController.text.trim(),
      phone: _phoneController.text.trim(),
      customId: _customIdController.text.trim(),
      gender: _gender,
    );

    if (mounted) {
      setState(() => _saving = false);
      if (res['success'] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("修改成功")));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(res['error'] ?? "修改失败")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "编辑资料",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _handleSave,
              child: const Text(
                "保存",
                style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel("昵称"),
            CrazyTextField(controller: _usernameController, hintText: "设置你的昵称"),
            const SizedBox(height: 20),
            _buildFieldLabel("自定义 ID (每月仅可修改两次)"),
            CrazyTextField(
              controller: _customIdController,
              hintText: "设置唯一 ID",
            ),
            const SizedBox(height: 20),
            _buildFieldLabel("手机号 (仅用于搜索)"),
            CrazyTextField(
              controller: _phoneController,
              hintText: "输入手机号",
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            _buildFieldLabel("性别"),
            Row(
              children: [
                _buildGenderOption("male", "♂ 男"),
                const SizedBox(width: 12),
                _buildGenderOption("female", "♀ 女"),
                const SizedBox(width: 12),
                _buildGenderOption("other", "👽 神秘生物"),
              ],
            ),
            const SizedBox(height: 20),
            _buildFieldLabel("个性签名"),
            CrazyTextField(
              controller: _bioController,
              hintText: "介绍一下你自己",
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }

  Widget _buildGenderOption(String value, String label) {
    final isSelected = _gender == value;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.amber.withValues(alpha: 0.1)
              : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.amber : Colors.transparent,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.amber : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class MyPostsPage extends StatefulWidget {
  final String userId;
  const MyPostsPage({super.key, required this.userId});

  @override
  State<MyPostsPage> createState() => _MyPostsPageState();
}

class _MyPostsPageState extends State<MyPostsPage> {
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyPosts();
  }

  Future<void> _fetchMyPosts() async {
    setState(() => _isLoading = true);
    try {
      final data = await supabase
          .from('post_main')
          .select('*, profiles!post_main_user_id_fkey(*), post_likes(user_id)')
          .eq('user_id', widget.userId)
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _posts = List<Map<String, dynamic>>.from(data).map((post) {
            final List likes = post['post_likes'] ?? [];
            final isLiked = likes.any((l) => l['user_id'] == widget.userId);
            return {...post, "isLiked": isLiked};
          }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return "";
    final date = DateTime.parse(timestamp).toLocal();
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) {
      return "${diff.inMinutes == 0 ? 1 : diff.inMinutes}m";
    }
    if (diff.inHours < 24) return "${diff.inHours}h";
    return "${date.month}/${date.day}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "我的动态",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : _posts.isEmpty
          ? const Center(
              child: Text("暂无动态", style: TextStyle(color: Colors.grey)),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: _posts.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: Color(0xFFF0F0F0)),
              itemBuilder: (context, index) => _buildPostCard(_posts[index]),
            ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final author = post['profiles'];
    final authorName = author?['username'] ?? "我";
    final List<dynamic> imageUrls = post['images'] ?? [];

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PostDetailPage(post: post)),
        ).then((_) => _fetchMyPosts());
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CrazyAvatar(fallbackText: authorName, size: 44, borderRadius: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatTime(post['created_at']),
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post['content'] ?? "",
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  if (imageUrls.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildImageGrid(imageUrls),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        (post['comment_count'] ?? 0).toString(),
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                      const SizedBox(width: 16),
                      Icon(
                        post['isLiked'] == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 16,
                        color: post['isLiked'] == true
                            ? Colors.red
                            : Colors.grey[400],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        (post['like_count'] ?? 0).toString(),
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid(List<dynamic> urls) {
    if (urls.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          urls[0],
          fit: BoxFit.cover,
          height: 180,
          width: 240,
        ),
      );
    }
    int columns = urls.length == 4 ? 2 : 3;
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = 6.0;
        final totalSpacing = spacing * (columns - 1);
        final itemWidth = (constraints.maxWidth - totalSpacing) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: urls.map((url) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                width: itemWidth,
                height: itemWidth,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class ProfilePage extends StatefulWidget {
  final String? userId;
  final VoidCallback onBack;
  const ProfilePage({super.key, this.userId, required this.onBack});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>> _profileFuture;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchProfile();
    if (widget.userId != null && widget.userId != AuthService.currentUser?.id) {
      _checkFollowStatus();
    }
  }

  Future<void> _checkFollowStatus() async {
    final following = await SocialService.isFollowing(widget.userId!);
    if (mounted) {
      setState(() => _isFollowing = following);
    }
  }

  Future<Map<String, dynamic>> _fetchProfile() async {
    final targetId = widget.userId ?? AuthService.currentUser?.id;
    if (targetId == null) throw Exception("未找到用户");

    final data = await AuthService.getProfile(targetId);
    if (data == null) throw Exception("获取 Profile 失败");

    return data;
  }

  Future<void> _toggleFollow() async {
    if (widget.userId == null) return;

    if (_isFollowing) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("取消关注"),
          content: const Text("确定要取消关注这位疯友吗？"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("点错了", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                "确认",
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    final success = _isFollowing
        ? await SocialService.unfollowUser(widget.userId!)
        : await SocialService.followUser(widget.userId!);
    if (success) {
      setState(() {
        _isFollowing = !_isFollowing;
        _profileFuture = _fetchProfile(); // 刷新以更新粉丝数
      });
    }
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
                        // 1. 头像区域 (已支持点击查看状态)
                        _buildAvatarSection(profile),
                        const SizedBox(height: 20),

                        // 个人状态显示 (Tag + 图片)
                        if (profile['status_text'] != null ||
                            profile['status_image'] != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (profile['status_text'] != null)
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          "# ${profile['status_text']}",
                                          style: const TextStyle(
                                            color: Colors.amber,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                if (profile['status_text'] != null &&
                                    profile['status_image'] != null)
                                  const SizedBox(height: 12),
                                if (profile['status_image'] != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      profile['status_image'],
                                      width: double.infinity,
                                      height: 150,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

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

                        // 关注按钮 (仅在查看他人主页时显示)
                        if (widget.userId != null &&
                            widget.userId != AuthService.currentUser?.id) ...[
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _toggleFollow,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isFollowing
                                  ? Colors.grey[200]
                                  : Colors.amber,
                              foregroundColor: _isFollowing
                                  ? Colors.black87
                                  : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 8,
                              ),
                            ),
                            child: Text(
                              _isFollowing ? "已关注" : "关注",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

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
                            Expanded(
                              child: _buildStatBox(
                                profile['stats_follower_count']?.toString() ??
                                    "0",
                                "粉丝",
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatBox(
                                profile['stats_following_count']?.toString() ??
                                    "0",
                                "关注",
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildStatBox(
                                profile['stats_friend_count']?.toString() ??
                                    "0",
                                "好友",
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatBox(points.toString(), "疯点"),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: _buildStatBox("0", "赞/收藏")),
                            const SizedBox(width: 8),
                            Expanded(child: _buildStatBox("0", "浏览记录")),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // 4. 功能列表
                        if (widget.userId == null ||
                            widget.userId == AuthService.currentUser?.id) ...[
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
                            onTap: () async {
                              final changed = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EditProfilePage(profile: profile),
                                ),
                              );
                              if (changed == true) {
                                setState(
                                  () => _profileFuture = _fetchProfile(),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildListTile(
                            Icons.history_rounded,
                            "我的动态",
                            "查看历史发布记录",
                            const Color(0xFFE0F2FE),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MyPostsPage(userId: profile['id']),
                                ),
                              );
                            },
                          ),
                        ] else ...[
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "更多操作",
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
                            Icons.person_add_outlined,
                            "加为好友",
                            "发送好友申请建立联系",
                            const Color(0xFFE0F2FE),
                            onTap: () async {
                              final senderId = AuthService.currentUser?.id;
                              if (senderId != null) {
                                final msg =
                                    await SocialService.sendFriendRequest(
                                      senderId: senderId,
                                      receiverId: profile['id'],
                                    );
                                if (mounted) {
                                  ScaffoldMessenger.of(
                                    context,
                                  ).showSnackBar(SnackBar(content: Text(msg)));
                                }
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildListTile(
                            Icons.history_rounded,
                            "Ta的动态",
                            "查看对方历史发布内容",
                            const Color(0xFFF3E8FF),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MyPostsPage(userId: profile['id']),
                                ),
                              );
                            },
                          ),
                        ],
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
              Icons.notifications_none_rounded,
              "通知设置",
              "管理推送消息与提醒",
              const Color(0xFFE0F2FE),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("偏好设置暂未开放")));
              },
            ),
            const SizedBox(height: 12),
            _buildListTile(
              Icons.lock_outline_rounded,
              "隐私设置",
              "谁可以看我的动态与资料",
              const Color(0xFFF3E8FF),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("偏好设置暂未开放")));
              },
            ),
            const SizedBox(height: 12),
            _buildListTile(
              Icons.no_accounts_outlined,
              "注销账号",
              "永久删除账号及所有数据",
              const Color(0xFFFEE2E2),
              onTap: () {
                Navigator.pop(context);
                _handleDeleteAccount();
              },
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
    final bool isMe =
        widget.userId == null || widget.userId == AuthService.currentUser?.id;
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
          Text(
            isMe ? "疯友档案" : "他人主页",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          if (isMe)
            CrazyIconButton(
              icon: Icons.logout_rounded,
              onTap: _handleLogout,
              bgColor: const Color(0xFFFEE2E2),
              iconColor: const Color(0xFFEF4444),
              size: 22,
            )
          else
            const SizedBox(width: 44),
        ],
      ),
    );
  }

  // 头像显示逻辑
  Widget _buildAvatarSection(Map<String, dynamic> profile) {
    final statusText = profile['status_text'];
    final statusImage = profile['status_image'];

    return GestureDetector(
      onTap: () {
        if (statusText != null || statusImage != null) {
          _showStatusDetail(context, profile);
        }
      },
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CrazyAvatar(
            avatarUrl: profile['avatar_url'],
            fallbackText: profile['username'],
            size: 100,
            borderRadius: 50,
          ),
          if (statusText != null && statusText.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.amber,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mood_rounded,
                size: 16,
                color: Colors.black,
              ),
            ),
        ],
      ),
    );
  }

  void _showStatusDetail(BuildContext context, Map<String, dynamic> profile) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (profile['status_image'] != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: Image.network(
                  profile['status_image'],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 250,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    profile['status_text'] ?? "暂无状态",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "这是我的今日发疯状态",
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("了解了"),
                  ),
                ],
              ),
            ),
          ],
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
