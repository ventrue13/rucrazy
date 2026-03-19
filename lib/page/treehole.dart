import 'package:flutter/material.dart';
import '../module/treehole/post.dart';
import '../module/treehole/detail.dart';
import '../services/auth.dart';
import '../services/social.dart';
import '../widgets/user_profile_card.dart';
import '../module/treehole/search.dart';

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
  String? _searchKeyword;

  /// 是否仅看互关 (蜂友圈)
  bool _isFriendCircle = false;

  /// 可用的二级标签列表
  final List<String> _subTags = ["推荐", "热门", "同城", "视频", "实时"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      // 当从发现切换到关注，或者从关注切换到发现时，可能需要更新 UI
      setState(() {});
      setState(() => _searchKeyword = null);
      _fetchPosts();
    });
    // 设置初始二级标签为推荐
    _selectedSubTag = "推荐";
    _fetchPosts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// 获取动态列表，支持按标签筛选和关注筛选
  Future<void> _fetchPosts() async {
    setState(() => _isLoading = true);
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      // 关注 Tab 的逻辑
      if (_tabController.index == 0) {
        List<String> targetUserIds = [];
        if (_isFriendCircle) {
          // 仅查看互关的人
          final mutualIds = await SocialService.fetchMutualFollowIds();
          targetUserIds = mutualIds;
        } else {
          // 查看关注的人
          final following = await supabase
              .from('follows')
              .select('following_id')
              .eq('follower_id', userId);
          targetUserIds = (following as List)
              .map((f) => f['following_id'] as String)
              .toList();
        }

        if (targetUserIds.isEmpty) {
          setState(() {
            _posts = [];
            _isLoading = false;
          });
          return;
        }

        final data = await supabase
            .from('post_main')
            .select(
              '*, profiles!post_main_user_id_fkey(*), post_likes(user_id)',
            )
            .inFilter('user_id', targetUserIds)
            .order('created_at', ascending: false);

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
      } else {
        // 发现 Tab 的逻辑
        if (_selectedSubTag == "热门") {
          // 热门内容逻辑 - 这里目前先按点赞数排序
          final data = await supabase
              .from('post_main')
              .select(
                '*, profiles!post_main_user_id_fkey(*), post_likes(user_id)',
              )
              .order('like_count', ascending: false)
              .limit(50);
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
          return;
        }

        var query = supabase
            .from('post_main')
            .select(
              '*, profiles!post_main_user_id_fkey(*), post_likes(user_id)',
            );

        if (_searchKeyword != null && _searchKeyword!.isNotEmpty) {
          query = query.ilike('content', '%$_searchKeyword%');
        }

        if (_selectedSubTag == "视频") {
          query = query.not('video_url', 'is', null);
        } else if (_selectedSubTag == "同城") {
          query = query.eq('tag', 'nearby');
        } else if (_selectedSubTag != "全部" &&
            _selectedSubTag != "推荐" &&
            _selectedSubTag != "实时") {
          query = query.eq('tag', _selectedSubTag);
        }

        final data = await (_selectedSubTag == "推荐"
            ? query
                  .order('like_count', ascending: false)
                  .order('created_at', ascending: false)
            : query.order('created_at', ascending: false));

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
          tabs: [
            Tab(
              child: GestureDetector(
                onTap: () {
                  if (_tabController.index == 0) {
                    // 如果已经是在关注页，点击触发切换蜂友圈
                    setState(() {
                      _isFriendCircle = !_isFriendCircle;
                    });
                    _fetchPosts();
                  } else {
                    _tabController.animateTo(0);
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_isFriendCircle ? "蜂友圈" : "关注"),
                    const SizedBox(width: 4),
                    Icon(
                      _isFriendCircle
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 16,
                      color: _tabController.index == 0
                          ? Colors.amber
                          : Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
            const Tab(text: "发现"),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.grey),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TreeholeSearchPage(),
                ),
              );
            },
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
        if (_searchKeyword != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text("搜索: $_searchKeyword"),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() => _searchKeyword = null);
                _fetchPosts();
              },
              backgroundColor: Colors.amber.withValues(alpha: 0.2),
              side: BorderSide.none,
            ),
          ),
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
                setState(() {
                  _selectedSubTag = tag;
                  _searchKeyword = null;
                });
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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.post_add, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _selectedSubTag == "热门" ? "暂无热门活动" : "暂无动态",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchPosts,
      color: Colors.black,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: _selectedSubTag == "热门" ? _posts.length + 1 : _posts.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
        itemBuilder: (context, index) {
          if (_selectedSubTag == "热门") {
            if (index == 0) return _buildBeeChart();
            return _buildPostCard(_posts[index - 1], rank: index);
          }
          return _buildPostCard(_posts[index]);
        },
      ),
    );
  }

  /// 构建“蜂榜”（微博热搜风）
  Widget _buildBeeChart() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9C4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department, color: Colors.orange),
              const SizedBox(width: 8),
              const Text(
                "蜂榜 · 热门活动",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                "实时更新",
                style: TextStyle(fontSize: 12, color: Colors.orange[800]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildHotActivityItem(
            1,
            "北京黑色羽绒服大赛",
            "爆",
            Colors.red,
            onTap: () {
              setState(() => _searchKeyword = "北京黑色羽绒服大赛");
              _fetchPosts();
            },
          ),
          _buildHotActivityItem(
            2,
            "春日发呆挑战",
            "热",
            Colors.orange,
            onTap: () {
              setState(() => _searchKeyword = "春日发呆挑战");
              _fetchPosts();
            },
          ),
          _buildHotActivityItem(
            3,
            "假如我是个疯子",
            "新",
            Colors.blue,
            onTap: () {
              setState(() => _searchKeyword = "假如我是个疯子");
              _fetchPosts();
            },
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Text(
                "查看完整榜单 >",
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotActivityItem(
    int rank,
    String title,
    String tag,
    Color tagColor, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                "$rank",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: rank <= 3 ? Colors.orange : Colors.grey,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: tagColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                tag,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post, {int? rank}) {
    final bool isAnon = post['is_anonymous'] ?? true;
    final author = post['profiles'];
    // 修复可能导致空白的问题：如果 author 为 null 且不是匿名，则显示占位符而不是报错
    if (!isAnon && author == null) {
      return const SizedBox.shrink(); // 或者显示一个“用户已注销”的占位
    }

    final authorName = isAnon ? "神秘路人" : (author['username'] ?? "路人");
    final avatarUrl = (!isAnon && author['avatar_url'] != null)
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
            GestureDetector(
              onTap: isAnon
                  ? null
                  : () {
                      if (author != null) {
                        UserProfileCard.show(context, author['id']);
                      }
                    },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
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
                  if (rank != null && rank <= 3)
                    Positioned(
                      top: -4,
                      left: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "TOP",
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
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
                            color: const Color(0xFFFEE2E2),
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
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 图片九宫格
                  if (imageUrls.isNotEmpty) _buildImageGrid(imageUrls),

                  // 视频播放器 (如果存在 video_url)
                  if (post['video_url'] != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                        image: post['video_thumbnail'] != null
                            ? DecorationImage(
                                image: NetworkImage(post['video_thumbnail']),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          size: 50,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],

                  if (imageUrls.isNotEmpty || post['video_url'] != null)
                    const SizedBox(height: 12),

                  // 底部操作栏
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionBtn(
                        icon: Icons.share_outlined,
                        label: "分享",
                        onTap: () {
                          // TODO: 真正的分享逻辑
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("分享功能开发中")),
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
