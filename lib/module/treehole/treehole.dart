import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // 需要在 pubspec.yaml 中添加 intl 依赖
import 'package:flutter/services.dart';
// 'post.dart' is used by other treehole modules; keep import when needed.
import '../bottle/bottle.dart';
import 'detail.dart';

import '../../data.dart';

class TreeholeContent extends StatefulWidget {
  const TreeholeContent({super.key});

  @override
  TreeholeContentState createState() => TreeholeContentState();
}

class TreeholeContentState extends State<TreeholeContent> {
  String selectedFilter = "全部";
  final List<String> filters = ["全部", "温和吐槽", "疯狂输出", "破防碎碎念", "日常打卡"];
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;
  // Local cache to track friend requests we've sent (to reflect UI immediately)
  final Map<String, bool> _sentFriendRequests = {};

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _showReportDialog({
    required String targetType,
    required String targetId,
  }) async {
    final reasons = ['Spam', 'Harassment', 'Inappropriate', 'Other'];
    String selected = reasons[0];
    final detailsCtrl = TextEditingController();
    final reporterId = supabase.auth.currentUser?.id;
    if (reporterId == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('举报内容'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    DropdownButton<String>(
                      value: selected,
                      items: reasons
                          .map(
                            (r) => DropdownMenuItem(value: r, child: Text(r)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => selected = v ?? selected),
                    ),
                    TextField(
                      controller: detailsCtrl,
                      decoration: const InputDecoration(hintText: '补充说明 (可选)'),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('提交'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      if (!mounted) return;
      await supabase.from('reports').insert({
        'reporter_id': reporterId,
        'target_type': targetType,
        'target_id': targetId,
        'reason': selected,
        'details': detailsCtrl.text.trim(),
        'status': 'open',
        'created_at': DateTime.now().toIso8601String(),
      });
      // If we just reported a post that's in the current list, mark it locally
      if (!mounted) return;
      setState(() {
        for (var p in _posts) {
          try {
            if (p['id']?.toString() == targetId) p['isReported'] = true;
          } catch (_) {}
        }
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已收到举报，我们会尽快处理')));
    } catch (e) {
      debugPrint('report failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('提交失败，请稍后重试')));
      }
    }
  }

  /// 供外部调用刷新
  Future<void> fetchPosts() async => _fetchPosts();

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
      // Use a join to fetch the author's profile in the same query.
      var query = supabase
          .from('ququ_posts')
          .select('*, profiles(*), post_likes(user_id)');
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
            Builder(
              builder: (context) {
                final receiverId = profile['id']?.toString();
                final alreadySent =
                    receiverId != null &&
                    _sentFriendRequests[receiverId] == true;
                return GestureDetector(
                  onTap: alreadySent
                      ? null
                      : () async {
                          final myId = supabase.auth.currentUser?.id;
                          if (myId == null) return;
                          final receiver = profile['id']?.toString();
                          if (myId == receiver) {
                            Navigator.pop(context);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("不能添加自己为好友")),
                              );
                            }
                            return;
                          }
                          Navigator.pop(context); // close profile dialog
                          // Capture messenger to avoid using BuildContext across async gaps
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.showSnackBar(
                            const SnackBar(content: Text("发送中...")),
                          );
                          try {
                            if (receiver == null) return;
                            final existing = await supabase
                                .from('friend_requests')
                                .select()
                                .match({
                                  'sender_id': myId,
                                  'receiver_id': receiver,
                                })
                                .maybeSingle();
                            if (existing != null &&
                                existing['status'] == 'pending') {
                              messenger.showSnackBar(
                                const SnackBar(content: Text("请求已发送，等待对方处理")),
                              );
                              setState(() {
                                _sentFriendRequests[receiver] = true;
                              });
                              return;
                            }
                            await supabase.from('friend_requests').insert({
                              'sender_id': myId,
                              'receiver_id': receiver,
                              'status': 'pending',
                              'created_at': DateTime.now().toIso8601String(),
                            });
                            setState(() {
                              _sentFriendRequests[receiver] = true;
                            });
                            messenger.showSnackBar(
                              const SnackBar(content: Text("好友请求已发送")),
                            );
                          } catch (e) {
                            debugPrint("send friend request failed: $e");
                            // if (mounted) {
                            //   ScaffoldMessenger.of(context).showSnackBar(
                            //     const SnackBar(content: Text("发送失败，请稍后重试")),
                            //   );
                            // }
                          }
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
                        BoxShadow(
                          offset: Offset(4, 4),
                          color: Colors.blueAccent,
                        ),
                      ],
                    ),
                    child: Text(
                      alreadySent ? '已发送' : '添加好友',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                );
              },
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
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) {
                              if (v == 'report') {
                                _showReportDialog(
                                  targetType: 'comment',
                                  targetId: comment['id'].toString(),
                                );
                              } else if (v == 'copy') {
                                Clipboard.setData(
                                  ClipboardData(text: comment['content']),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('已复制评论内容')),
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'report',
                                child: Text('举报'),
                              ),
                              const PopupMenuItem(
                                value: 'copy',
                                child: Text('复制'),
                              ),
                            ],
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
    return SafeArea(
      child: Column(
        children: [
          // const SizedBox(height: 10),
          // _buildHeader(),
          const SizedBox(height: 20),
          _buildFilterBar(),
          const SizedBox(height: 10),
          Expanded(
            child: RefreshIndicator(
              onRefresh: fetchPosts,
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
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final bool isAnon = post['is_anonymous'] ?? true;
    final author = post['profiles'];
    // Calculate simple tag (gender/age) for non-anonymous users
    String? tagLabel;
    if (!isAnon && author != null) {
      final g = (author['gender'] ?? '').toString();
      String genderSymbol = '';
      if (g.toLowerCase().startsWith('m')) genderSymbol = '♂';
      if (g.toLowerCase().startsWith('f')) genderSymbol = '♀';
      int? age;
      try {
        if (author['birthday'] != null) {
          final bd = DateTime.parse(author['birthday'].toString());
          final now = DateTime.now();
          age = now.year - bd.year - ((now.month < bd.month || (now.month == bd.month && now.day < bd.day)) ? 1 : 0);
        }
      } catch (_) {}
      tagLabel = ((genderSymbol.isNotEmpty ? '$genderSymbol ' : '') + (age != null ? age.toString() : '')).trim();
      if (tagLabel == '') tagLabel = null;
    }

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
                if (tagLabel != null)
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
                      tagLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                if (post['isReported'] == true)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Row(
                      children: const [
                        Icon(Icons.flag, color: Colors.orange, size: 14),
                        SizedBox(width: 6),
                        Text(
                          '已举报',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ],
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

  // 当 TreeholeContent 被嵌入在 Chat 页面时，顶部 Header 由 Chat 负责显示。
  // 若将来需要独立页面，保留该方法以便复用。
  // 如果 TreeholeContent 在未来需要独立页面时会使用到 Header。
  // 当前嵌入 Chat 时，通常由 Chat 的 AppBar 负责显示标题，因此
  // 该方法保留为可复用组件，允许按需启用而不会触发 unused_element 报告。
  // ignore: unused_element
  Widget _buildHeader() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSquareBtn(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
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
        // Post menu button (share/report/copy)
        PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'report') {
              _showReportDialog(
                targetType: 'post',
                targetId: post['id'].toString(),
              );
            } else if (v == 'copy') {
              Clipboard.setData(ClipboardData(text: post['content'] ?? ''));
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('已复制内容')));
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'report', child: Text('举报')),
            PopupMenuItem(value: 'copy', child: Text('复制')),
          ],
        ),
        const SizedBox(width: 8),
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

  // 发帖按钮在嵌入场景下由外层页面（如 ChatPage）提供，
  // 保留此方法已被移除以消除未使用警告。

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
                if (!mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('发送失败，请稍后重试')));
                return; // keep sheet open and preserve text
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
