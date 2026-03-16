import 'package:flutter/material.dart';
import '../module/treehole/post.dart';
import '../module/treehole/detail.dart';
import '../services/auth.dart';

class TreeholePage extends StatefulWidget {
  const TreeholePage({super.key});

  @override
  State<TreeholePage> createState() => _TreeholePageState();
}

class _TreeholePageState extends State<TreeholePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;

  /// 当前选中的二级标签（分类）
  String _selectedSubTag = "全部";

  /// 可用的二级标签列表
  final List<String> _subTags = ["全部", "日常分享", "干饭", "摸鱼", "吐槽", "运动"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchPosts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// 获取动态列表，支持按标签筛选
  Future<void> _fetchPosts() async {
    setState(() => _isLoading = true);
    final userId = supabase.auth.currentUser?.id;
    try {
      // 保持与 ExplorePage 类似的查询风格
      var query = supabase
          .from('post_main')
          .select('*, profiles!post_main_user_id_fkey(*), post_likes(user_id)');

      // 如果选了特定标签，增加筛选条件
      if (_selectedSubTag != "全部") {
        query = query.eq('tag', _selectedSubTag);
      }

      final data = await query.order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _posts = List<Map<String, dynamic>>.from(data).map((post) {
            final List likes = post['post_likes'] ?? [];
            final isLiked = likes.any((l) => l['user_id'] == userId);
            return {...post, "isLiked": isLiked};
          }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("获取动态失败: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleLike(Map<String, dynamic> post) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final postId = post['id'];
    final bool currentlyLiked = post['isLiked'];

    setState(() {
      post['isLiked'] = !currentlyLiked;
      post['like_count'] = currentlyLiked
          ? (post['like_count'] ?? 1) - 1
          : (post['like_count'] ?? 0) + 1;
    });

    try {
      if (currentlyLiked) {
        await supabase.from('post_likes').delete().match({
          'post_id': postId,
          'user_id': userId,
        });
      } else {
        await supabase.from('post_likes').insert({
          'post_id': postId,
          'user_id': userId,
        });
      }
      await supabase
          .from('post_main')
          .update({'like_count': post['like_count']})
          .eq('id', postId);
    } catch (e) {
      _fetchPosts(); // 回滚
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
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.filter_alt_outlined, color: Colors.grey),
          onPressed: () {},
        ),
        title: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.normal,
          ),
          indicatorColor: Colors.amber,
          indicatorSize: TabBarIndicatorSize.label,
          indicatorWeight: 3,
          dividerColor: Colors.transparent,
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          tabs: const [
            Tab(text: "关注"),
            Tab(text: "发现"),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.grey),
            onPressed: () {},
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeed(), // 关注 (暂时复用)
          _buildDiscoveryPage(), // 发现 (带二级标签)
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        shape: const CircleBorder(),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PostPage()),
          );
          _fetchPosts(); // 发布返回后刷新
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  /// 构建“发现”页面（包含二级标签栏）
  Widget _buildDiscoveryPage() {
    return Column(
      children: [
        // 二级标签横向滚动列表
        _buildSubTabBar(),
        const Divider(height: 1, color: Color(0xFFF0F0F0)),
        Expanded(child: _buildFeed()),
      ],
    );
  }

  /// 构建二级标签栏
  Widget _buildSubTabBar() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _subTags.length,
        itemBuilder: (context, index) {
          final tag = _subTags[index];
          final isActive = _selectedSubTag == tag;
          return GestureDetector(
            onTap: () {
              if (_selectedSubTag != tag) {
                setState(() => _selectedSubTag = tag);
                _fetchPosts();
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isActive ? Colors.black : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                tag,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.black54,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeed() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.black),
      );
    }
    if (_posts.isEmpty) {
      return const Center(
        child: Text("暂无动态", style: TextStyle(color: Colors.grey)),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchPosts,
      color: Colors.black,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: _posts.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
        itemBuilder: (context, index) {
          return _buildPostCard(_posts[index]);
        },
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final bool isAnon = post['is_anonymous'] ?? true;
    final author = post['profiles'];
    final authorName = isAnon ? "神秘路人" : (author?['username'] ?? "路人");
    final avatarUrl = (!isAnon && author?['avatar_url'] != null)
        ? author['avatar_url']
        : null;

    // 从 post['images'] 读取真实图片数组
    final List<dynamic> imageUrls = post['images'] ?? [];

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PostDetailPage(post: post)),
        ).then((_) => _fetchPosts());
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 左侧：头像
            CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFFF5F5F5),
              backgroundImage: avatarUrl != null
                  ? NetworkImage(avatarUrl)
                  : null,
              child: avatarUrl == null
                  ? const Text("👤", style: TextStyle(fontSize: 20))
                  : null,
            ),
            const SizedBox(width: 12),
            // 右侧：内容区
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 头部：昵称 + 时间 + 更多
                  Row(
                    children: [
                      Text(
                        authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (post['tag'] != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2), // 浅红/浅绿 等
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            post['tag'],
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        _formatTime(post['created_at']),
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.more_horiz, size: 16, color: Colors.grey[400]),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 正文
                  Text(
                    post['content'] ?? "",
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 图片九宫格
                  if (imageUrls.isNotEmpty) _buildImageGrid(imageUrls),

                  if (imageUrls.isNotEmpty) const SizedBox(height: 12),

                  // 底部操作栏
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionBtn(
                        icon: Icons.share_outlined,
                        label: "分享",
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (context) => ShareBottomSheet(post: post),
                          );
                        },
                      ),
                      _buildActionBtn(
                        icon: Icons.chat_bubble_outline,
                        label: (post['comment_count'] ?? 0).toString(),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PostDetailPage(post: post),
                            ),
                          ).then((_) => _fetchPosts());
                        },
                      ),
                      _buildActionBtn(
                        icon: post['isLiked'] == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        iconColor: post['isLiked'] == true
                            ? Colors.red
                            : Colors.grey,
                        label: (post['like_count'] ?? 0).toString(),
                        onTap: () => _toggleLike(post),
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
    if (urls.isEmpty) return const SizedBox();

    if (urls.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          urls[0].toString(),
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
                url.toString(),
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

  Widget _buildActionBtn({
    required IconData icon,
    required String label,
    Color iconColor = Colors.grey,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 4),
            Text(
              label == "0" ? "评论" : label, // 如果是0就显示文案
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
