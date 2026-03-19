import 'package:flutter/material.dart';
import '../widgets/crazy_ui.dart';
import '../services/auth.dart';
import '../services/social.dart';
import '../module/treehole/detail.dart';
import '../module/profile/settings.dart';

// -----------------------------------------------------------------------------
// 1. Edit Profile Page
// -----------------------------------------------------------------------------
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

// -----------------------------------------------------------------------------
// 2. Profile Posts Tab (Grid / List View)
// -----------------------------------------------------------------------------
class _ProfilePostsTab extends StatefulWidget {
  final String userId;
  final bool isGridView;
  const _ProfilePostsTab({required this.userId, required this.isGridView});

  @override
  State<_ProfilePostsTab> createState() => _ProfilePostsTabState();
}

class _ProfilePostsTabState extends State<_ProfilePostsTab>
    with AutomaticKeepAliveClientMixin {
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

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
            final isLiked = likes.any(
              (l) => l['user_id'] == AuthService.currentUser?.id,
            );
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
    if (diff.inMinutes < 60)
      return "${diff.inMinutes == 0 ? 1 : diff.inMinutes}m";
    if (diff.inHours < 24) return "${diff.inHours}h";
    return "${date.month}/${date.day}";
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isLoading)
      return const Center(
        child: CircularProgressIndicator(color: Colors.black),
      );
    if (_posts.isEmpty)
      return const Center(
        child: Text("暂无动态", style: TextStyle(color: Colors.grey)),
      );

    if (widget.isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(2),
        physics: const ClampingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
          childAspectRatio: 1,
        ),
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          final List images = post['images'] ?? [];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PostDetailPage(post: post),
                ),
              ).then((_) => _fetchMyPosts());
            },
            child: images.isNotEmpty
                ? Image.network(images[0], fit: BoxFit.cover)
                : Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Center(
                      child: Text(
                        post['content'] ?? "",
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
          );
        },
      );
    }

    // List View Mode
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 10),
      physics: const ClampingScrollPhysics(),
      itemCount: _posts.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
      itemBuilder: (context, index) => _buildPostListCard(_posts[index]),
    );
  }

  Widget _buildPostListCard(Map<String, dynamic> post) {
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

// -----------------------------------------------------------------------------
// 3. Main Profile Page (Redesigned)
// -----------------------------------------------------------------------------
class ProfilePage extends StatefulWidget {
  final String? userId;
  final VoidCallback onBack;
  const ProfilePage({super.key, this.userId, required this.onBack});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>> _profileFuture;
  bool _isFollowing = false;
  late TabController _tabController;
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchProfile();
    if (widget.userId != null && widget.userId != AuthService.currentUser?.id) {
      _checkFollowStatus();
    }
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkFollowStatus() async {
    final following = await SocialService.isFollowing(widget.userId!);
    if (mounted) setState(() => _isFollowing = following);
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
        _profileFuture = _fetchProfile();
      });
    }
  }

  void _showSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsPage()),
    );
  }

  void _editProfile(Map<String, dynamic> profile) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(profile: profile),
      ),
    );
    if (changed == true) setState(() => _profileFuture = _fetchProfile());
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
    return CrazyBadge(label: label, color: color, fontSize: 10);
  }

  @override
  Widget build(BuildContext context) {
    final isMe =
        widget.userId == null || widget.userId == AuthService.currentUser?.id;

    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<Map<String, dynamic>>(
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
          final level = profile['level'] ?? 1;
          final gender = profile['gender'] ?? 'other';
          final targetId = profile['id'];

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      // Header Section with Banner and Avatar
                      SizedBox(
                        height: 220,
                        child: Stack(
                          children: [
                            // Banner
                            Container(
                              height: 160,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFE0E7FF),
                                    Color(0xFFF3E8FF),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                            ),
                            // Safe Area Top Controls
                            Positioned(
                              top: MediaQuery.of(context).padding.top + 10,
                              left: 16,
                              right: 16,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  if (widget.userId != null)
                                    CrazyIconButton(
                                      icon: Icons.arrow_back_ios_new,
                                      bgColor: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      onTap: widget.onBack,
                                      size: 20,
                                    )
                                  else
                                    const SizedBox(width: 44),
                                  if (isMe)
                                    CrazyIconButton(
                                      icon: Icons.settings_rounded,
                                      bgColor: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      onTap: () => _showSettings(context),
                                      size: 22,
                                    )
                                  else
                                    const SizedBox(width: 44),
                                ],
                              ),
                            ),
                            // Avatar
                            Positioned(
                              bottom: 0,
                              left: 20,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: CrazyAvatar(
                                  avatarUrl: profile['avatar_url'],
                                  fallbackText: username,
                                  size: 86,
                                  borderRadius: 43,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Bio Section
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                CrazyBadge(
                                  label: "Lv.$level 发疯家",
                                  color: const Color(0xFFD97706),
                                  fontSize: 10,
                                ),
                                const SizedBox(width: 8),
                                _buildGenderBadge(gender),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              bio,
                              style: const TextStyle(
                                color: Color(0xFF4B5563),
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Edit & Share Buttons
                            Row(
                              children: [
                                if (isMe) ...[
                                  Expanded(
                                    flex: 3,
                                    child: _buildActionButton(
                                      "编辑资料",
                                      onTap: () => _editProfile(profile),
                                      isPrimary: false,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 1,
                                    child: _buildActionButton(
                                      "",
                                      icon: Icons.share_rounded,
                                      onTap: () {}, // TODO: Share functionality
                                      isPrimary: false,
                                    ),
                                  ),
                                ] else ...[
                                  Expanded(
                                    flex: 3,
                                    child: _buildActionButton(
                                      _isFollowing ? "已关注" : "关注",
                                      onTap: _toggleFollow,
                                      isPrimary: !_isFollowing,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 1,
                                    child: _buildActionButton(
                                      "",
                                      icon: Icons.chat_bubble_outline_rounded,
                                      onTap: () {}, // TODO: Chat functionality
                                      isPrimary: false,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Stats Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem(
                                  profile['stats_post_count']?.toString() ??
                                      "0",
                                  "帖子",
                                ),
                                _buildStatItem(
                                  profile['stats_follower_count']?.toString() ??
                                      "0",
                                  "粉丝",
                                ),
                                _buildStatItem(
                                  profile['stats_following_count']
                                          ?.toString() ??
                                      "0",
                                  "关注",
                                ),
                                _buildStatItem(
                                  profile['points']?.toString() ?? "0",
                                  "疯点",
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      indicatorColor: Colors.black,
                      indicatorWeight: 2,
                      indicatorSize: TabBarIndicatorSize.label,
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.grey,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      tabs: const [
                        Tab(text: "动态"),
                        Tab(text: "赞与收藏"),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        _isGridView
                            ? Icons.view_agenda_outlined
                            : Icons.grid_view_outlined,
                        size: 20,
                        color: Colors.black54,
                      ),
                      onPressed: () =>
                          setState(() => _isGridView = !_isGridView),
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _ProfilePostsTab(userId: targetId, isGridView: _isGridView),
                const Center(
                  child: Text("赞与收藏内容", style: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(
    String text, {
    IconData? icon,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: isPrimary ? Colors.amber : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(
                icon,
                size: 20,
                color: isPrimary ? Colors.white : Colors.black87,
              )
            : Text(
                text,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isPrimary ? Colors.white : Colors.black87,
                ),
              ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Widget trailing;

  _SliverAppBarDelegate(this.tabBar, {required this.trailing});

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          tabBar,
          Positioned(right: 8, child: trailing),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
