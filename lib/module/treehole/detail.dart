import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data.dart';
// 引入 base 以便获取 context 或其他工具，如无特殊依赖可保持现状
// 关键：需要引入 conversation 相关模型或直接操作数据库

class PostDetailPage extends StatefulWidget {
  final Map<String, dynamic> post;

  const PostDetailPage({super.key, required this.post});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  late Map<String, dynamic> _currentPost;
  List<Map<String, dynamic>> _comments = [];
  bool _isLoadingComments = true;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentPost = widget.post;
    _fetchComments();
  }

  String _formatDateTime(String? timestamp) {
    if (timestamp == null) return "";
    final date = DateTime.parse(timestamp).toLocal();
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  Future<void> _fetchComments() async {
    try {
      final data = await supabase
          .from('post_comments')
          .select('*, profiles(*)')
          .eq('post_id', _currentPost['id'])
          .order('created_at', ascending: true);

      if (mounted) {
        setState(() {
          _comments = List<Map<String, dynamic>>.from(data);
          _isLoadingComments = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch comments error: $e");
    }
  }

  Future<void> _toggleLike() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final bool isLiked = _currentPost['isLiked'] ?? false;
    final int newCount = isLiked
        ? (_currentPost['like_count'] - 1)
        : (_currentPost['like_count'] + 1);

    setState(() {
      _currentPost['isLiked'] = !isLiked;
      _currentPost['like_count'] = newCount;
    });

    try {
      if (isLiked) {
        await supabase.from('post_likes').delete().match({
          'post_id': _currentPost['id'],
          'user_id': userId,
        });
      } else {
        await supabase.from('post_likes').insert({
          'post_id': _currentPost['id'],
          'user_id': userId,
        });
      }
      await supabase
          .from('ququ_posts')
          .update({'like_count': newCount})
          .eq('id', _currentPost['id']);
    } catch (e) {
      _fetchComments(); // Error recovery
    }
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    try {
      await supabase.from('post_comments').insert({
        'post_id': _currentPost['id'],
        'user_id': supabase.auth.currentUser!.id,
        'content': text,
        'is_anonymous': true,
      });

      _commentController.clear();
      if (!mounted) return;
      FocusScope.of(context).unfocus();

      final newCommentCount = (_currentPost['comment_count'] ?? 0) + 1;
      await supabase
          .from('ququ_posts')
          .update({'comment_count': newCommentCount})
          .eq('id', _currentPost['id']);

      setState(() {
        _currentPost['comment_count'] = newCommentCount;
      });

      _fetchComments();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("评论失败")));
    }
  }

  // --- 新增：分享弹窗逻辑 ---
  void _showShareModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _ShareBottomSheet(post: _currentPost),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMainPostCard(),
                  const SizedBox(height: 30),
                  const Text(
                    "全部评论",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 15),
                  _isLoadingComments
                      ? const Center(child: CircularProgressIndicator())
                      : _buildCommentList(),
                ],
              ),
            ),
          ),
          _buildBottomInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context, _currentPost),
      ),
      title: const Text(
        "蛐蛐详情",
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900),
      ),
      centerTitle: true,
      shape: const Border(bottom: BorderSide(color: Colors.black, width: 2)),
      // 新增：右侧更多按钮
      actions: [
        IconButton(
          icon: const Icon(Icons.more_horiz, color: Colors.black),
          onPressed: _showShareModal,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMainPostCard() {
    final bool isAnon = _currentPost['is_anonymous'] ?? true;
    final author = _currentPost['profiles'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(width: 3, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildAvatar(isAnon, author?['avatar_url']),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAnon ? "神秘路人" : (author?['username'] ?? "路人"),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    _formatDateTime(_currentPost['created_at']),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (_currentPost['tag'] != null) _buildTag(_currentPost['tag']),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _currentPost['content'] ?? "",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildInteractionItem(
                _currentPost['isLiked']
                    ? Icons.favorite
                    : Icons.favorite_border,
                _currentPost['like_count'].toString(),
                _currentPost['isLiked'] ? Colors.red : Colors.black,
                _toggleLike,
              ),
              const SizedBox(width: 20),
              _buildInteractionItem(
                Icons.chat_bubble_outline,
                _currentPost['comment_count'].toString(),
                Colors.black,
                () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentList() {
    if (_comments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            "暂无评论，快来抢沙发~",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _comments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final comment = _comments[index];
        final bool cAnon = comment['is_anonymous'] ?? true;
        final cAuthor = comment['profiles'];

        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(width: 2, color: Colors.black),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildAvatar(cAnon, cAuthor?['avatar_url'], size: 14),
                  const SizedBox(width: 8),
                  Text(
                    cAnon ? "神秘路人" : (cAuthor?['username'] ?? "路人"),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDateTime(comment['created_at']),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 36),
                child: Text(
                  comment['content'] ?? "",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        15,
        20,
        MediaQuery.of(context).padding.bottom + 15,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(width: 2, color: Colors.black),
              ),
              child: TextField(
                controller: _commentController,
                decoration: const InputDecoration(
                  hintText: "友善蛐蛐...",
                  border: InputBorder.none,
                  hintStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _submitComment,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isAnon, String? url, {double size = 18}) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(width: 2, color: Colors.black),
      ),
      child: CircleAvatar(
        radius: size,
        backgroundColor: Colors.white,
        backgroundImage: (!isAnon && url != null) ? NetworkImage(url) : null,
        child: isAnon ? Text("👤", style: TextStyle(fontSize: size)) : null,
      ),
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 1.5, color: Colors.black),
      ),
      child: Text(
        tag,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
      ),
    );
  }

  Widget _buildInteractionItem(
    IconData icon,
    String count,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 6),
          Text(
            count,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// --- 新增：底部分享弹窗组件 ---
class _ShareBottomSheet extends StatefulWidget {
  final Map<String, dynamic> post;

  const _ShareBottomSheet({required this.post});

  @override
  State<_ShareBottomSheet> createState() => _ShareBottomSheetState();
}

class _ShareBottomSheetState extends State<_ShareBottomSheet> {
  List<Map<String, dynamic>> _recentConversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRecentConversations();
  }

  Future<void> _fetchRecentConversations() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    // 获取最近参与的 5 个对话
    try {
      final data = await supabase
          .from('conversation_participants')
          .select('conversation:conversations(*)')
          .eq('user_id', myId)
          .order(
            'last_read_at',
            ascending: false,
          ) // 假设有字段记录活跃度，或用 conversations.updated_at 排序
          .limit(5);

      // 注意：这里 Supabase 关联查询返回的结构可能需要适配
      // 假设 data = [{ 'conversation': { 'id': ..., 'name': ..., 'avatar_url': ... } }, ...]

      setState(() {
        _recentConversations = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Load conversations failed: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _shareToConversation(Map<String, dynamic> conversation) async {
    final myId = supabase.auth.currentUser?.id;
    final convId = conversation['id'];

    try {
      // 1. 发送特殊类型的消息 post_share
      await supabase.from('messages').insert({
        'conversation_id': convId,
        'sender_id': myId,
        'message_type': 'post_share',
        'content': '[分享] ${widget.post['content'] ?? '一段蛐蛐'}',
        'metadata': widget.post, // 将帖子完整数据存入 metadata，便于展示和跳转
      });

      // 2. 更新会话最后一条消息
      await supabase
          .from('conversations')
          .update({
            'last_message': '[分享] 蛐蛐帖子',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', convId);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("已分享给 ${conversation['name']}")));
      }
    } catch (e) {
      debugPrint("Share failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFFFDFDF0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(width: 3, color: Colors.black)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "分享至",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 15),
          // Row 1: Conversations
          SizedBox(
            height: 90,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _recentConversations.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 15),
                    itemBuilder: (context, index) {
                      final item = _recentConversations[index];
                      final conv = item['conversation'] as Map<String, dynamic>;
                      return _buildShareAvatar(
                        conv['name'] ?? '未知',
                        conv['avatar_url'] ?? '💬',
                        () => _shareToConversation(conv),
                      );
                    },
                  ),
          ),
          const Divider(height: 30, thickness: 1),
          // Row 2: Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionBtn(Icons.flag_outlined, "举报", () {}),
              _buildActionBtn(Icons.thumb_down_off_alt_outlined, "不喜欢", () {}),
              _buildActionBtn(Icons.link, "复制链接", () {}),
              _buildActionBtn(Icons.download_outlined, "保存图片", () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShareAvatar(String name, String avatar, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(width: 2, color: Colors.black),
            ),
            alignment: Alignment.center,
            child: avatar.startsWith('http')
                ? CircleAvatar(
                    backgroundImage: NetworkImage(avatar),
                    radius: 24,
                  )
                : Text(avatar, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 60,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(width: 2, color: Colors.black),
            ),
            child: Icon(icon, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
