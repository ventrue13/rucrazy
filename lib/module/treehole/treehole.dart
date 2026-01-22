import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // 需要在 pubspec.yaml 中添加 intl 依赖
import 'post.dart';
import 'bottle.dart';
import 'detail.dart';

import '../../data.dart';

class TreeholePage extends StatefulWidget {
  const TreeholePage({super.key});

  @override
  State<TreeholePage> createState() => _TreeholePageState();
}

class _TreeholePageState extends State<TreeholePage> {
  String selectedFilter = "全部";
  final List<String> filters = ["全部", "温和吐槽", "疯狂输出", "破防碎碎念", "日常打卡"];
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  /// 格式化时间显示
  String _formatDateTime(String? timestamp) {
    if (timestamp == null) return "";
    final date = DateTime.parse(timestamp).toLocal();
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return "${diff.inMinutes}分钟前";
    } else if (diff.inHours < 24) {
      return "${diff.inHours}小时前";
    } else {
      return DateFormat('MM-dd HH:mm').format(date);
    }
  }

  Future<void> _fetchPosts() async {
    setState(() => _isLoading = true);
    final userId = supabase.auth.currentUser?.id;
    try {
      var query = supabase
          .from('ququ_posts')
          .select(
            '*, profiles!ququ_posts_user_id_fkey(*), post_likes(user_id)',
          );
      if (selectedFilter != "全部") query = query.eq('tag', selectedFilter);
      final data = await query.order('created_at', ascending: false);
      setState(() {
        _posts = List<Map<String, dynamic>>.from(data).map((post) {
          final List likes = post['post_likes'] ?? [];
          final isLiked = likes.any((l) => l['user_id'] == userId);
          return {...post, "isLiked": isLiked};
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("获取蛐蛐列表失败: $e");
      setState(() => _isLoading = false);
    }
  }

  // 1. 资料弹窗逻辑
  void _showUserProfile(Map<String, dynamic> profile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFDFDF0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: const BorderSide(width: 4, color: Colors.black),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(width: 3, color: Colors.black),
              ),
              child: CircleAvatar(
                radius: 40,
                backgroundImage: profile['avatar_url'] != null
                    ? NetworkImage(profile['avatar_url'])
                    : null,
                child: profile['avatar_url'] == null
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              profile['username'] ?? "神秘路人",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              profile['bio'] ?? "这个家伙很懒...",
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("已发送好友请求")));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(offset: Offset(4, 4), color: Colors.blueAccent),
                  ],
                ),
                child: const Text(
                  "添加好友",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. 评论区（显示评论时间）
  void _showCommentsSheet(Map<String, dynamic> post) {
    final TextEditingController commentController = TextEditingController();
    final postId = post['id'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                "评论区 💬",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const Divider(height: 30),
              Expanded(
                child: FutureBuilder(
                  future: supabase
                      .from('post_comments')
                      .select('*, profiles(*)')
                      .eq('post_id', postId)
                      .order('created_at', ascending: false),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final comments = snapshot.data as List<dynamic>? ?? [];
                    return ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        final bool cAnon = comment['is_anonymous'] ?? true;
                        final cAuthor = comment['profiles'];
                        return ListTile(
                          leading: GestureDetector(
                            onTap: cAnon
                                ? null
                                : () => _showUserProfile(cAuthor),
                            child: CircleAvatar(
                              backgroundImage:
                                  (!cAnon && cAuthor?['avatar_url'] != null)
                                  ? NetworkImage(cAuthor['avatar_url'])
                                  : null,
                              child: cAnon ? const Text("👤") : null,
                            ),
                          ),
                          title: Text(
                            cAnon ? "神秘路人" : (cAuthor?['username'] ?? "路人"),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(comment['content']),
                          trailing: Text(
                            _formatDateTime(comment['created_at']),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              _buildCommentInput(commentController, post),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildHeader(),
            const SizedBox(height: 20),
            _buildFilterBar(),
            const SizedBox(height: 10),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchPosts,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        itemCount: _posts.length,
                        itemBuilder: (context, index) =>
                            _buildPostCard(_posts[index]),
                      ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFab(),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final bool isAnon = post['is_anonymous'] ?? true;
    final author = post['profiles'];

    return GestureDetector(
      onTap: () {
        // 点击整个卡片进入帖子界面，此处可根据需要传入具体 Post 对象
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PostDetailPage(post: post)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(width: 3.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(8, 8), color: Colors.black),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: isAnon ? null : () => _showUserProfile(author),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(width: 2, color: Colors.black),
                    ),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundImage:
                          (!isAnon && author?['avatar_url'] != null)
                          ? NetworkImage(author['avatar_url'])
                          : null,
                      child: isAnon ? const Text("👤") : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAnon ? "神秘路人" : (author?['username'] ?? "无名大侠"),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      _formatDateTime(post['created_at']),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (post['tag'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(width: 1.5, color: Colors.black),
                    ),
                    child: Text(
                      post['tag'],
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              post['content'] ?? "",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            _buildInteractionRow(post),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSquareBtn(
            Icons.arrow_back_ios_new,
            () => Navigator.pop(context),
          ),
          const Column(
            children: [
              Text(
                "蛐蛐 🦗",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 4),
              Divider(height: 4, thickness: 4, color: Colors.blueAccent),
            ],
          ),
          _buildSquareBtn(
            Icons.waves,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BottlePage()),
              );
            },
            bgColor: const Color(0xFF3B82F6),
            iconColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: filters.map((filter) {
          bool isSelected = selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() => selectedFilter = filter);
                _fetchPosts();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(width: 2.5, color: Colors.black),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInteractionRow(Map<String, dynamic> post) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildInteraction(
          post['isLiked'] ? Icons.favorite : Icons.favorite_border,
          post['like_count'].toString(),
          post['isLiked'] ? Colors.red : Colors.grey.shade400,
          () => _toggleLike(post),
        ),
        const SizedBox(width: 25),
        _buildInteraction(
          Icons.chat_bubble_outline,
          post['comment_count'].toString(),
          Colors.grey.shade400,
          () => _showCommentsSheet(post),
        ),
      ],
    );
  }

  Widget _buildInteraction(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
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
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(width: 2.5, color: Colors.black),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _buildFab() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PostPage()),
        );
        _fetchPosts();
      },
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(width: 3.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(5, 5), color: Colors.black),
          ],
        ),
        child: const Icon(Icons.add, size: 35, color: Colors.black),
      ),
    );
  }

  Future<void> _toggleLike(Map<String, dynamic> post) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    final postId = post['id'];
    final bool currentlyLiked = post['isLiked'];
    setState(() {
      post['isLiked'] = !currentlyLiked;
      post['like_count'] = currentlyLiked
          ? post['like_count'] - 1
          : post['like_count'] + 1;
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
          .from('ququ_posts')
          .update({'like_count': post['like_count']})
          .eq('id', postId);
    } catch (e) {
      _fetchPosts();
    }
  }

  Widget _buildCommentInput(
    TextEditingController controller,
    Map<String, dynamic> post,
  ) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "友善蛐蛐...",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blueAccent),
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              try {
                await supabase.from('post_comments').insert({
                  'post_id': post['id'],
                  'user_id': supabase.auth.currentUser!.id,
                  'content': controller.text.trim(),
                  'is_anonymous': true, // 默认评论匿名
                });
                await supabase
                    .from('ququ_posts')
                    .update({'comment_count': post['comment_count'] + 1})
                    .eq('id', post['id']);
              } catch (e) {
                debugPrint("Error adding comment: $e");
              }
              controller.clear();
              if (!mounted) return;
              Navigator.pop(context);
              _fetchPosts();
            },
          ),
        ],
      ),
    );
  }
}
