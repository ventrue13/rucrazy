import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data.dart';
import '../chat/conversation.dart';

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
        ? ((_currentPost['like_count'] ?? 1) - 1)
        : ((_currentPost['like_count'] ?? 0) + 1);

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

  void _showShareModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ShareBottomSheet(post: _currentPost),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMainPostCard(),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(color: Color(0xFFF5F5F5), thickness: 1),
                  ),
                  const Text(
                    "全部评论",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _isLoadingComments
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.grey,
                            ),
                          ),
                        )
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
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black87,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context, _currentPost),
      ),
      title: const Text(
        "详情",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.more_horiz, color: Colors.black87),
          onPressed: _showShareModal,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMainPostCard() {
    final bool isAnon = _currentPost['is_anonymous'] ?? true;
    final author = _currentPost['profiles'];
    final List<dynamic> images = _currentPost['images'] ?? [];
    // compute tagLabel similar to list view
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildAvatar(isAnon, author?['avatar_url'], size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAnon ? "神秘路人" : (author?['username'] ?? "路人"),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  _formatDateTime(_currentPost['created_at']),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const Spacer(),
            if (!isAnon && author?['id'] != null)
              IconButton(
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  color: Colors.black87,
                ),
                onPressed: () async {
                  final targetId = author!['id'] as String;
                  final convId = await getOrCreatePrivateConversation(targetId);
                  if (convId != null) {
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ConversationPage(
                          name: author['username'] ?? '私聊',
                          avatar: author['avatar_url'] ?? '👤',
                          conversationId: convId,
                        ),
                      ),
                    );
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text('无法创建会话')));
                    }
                  }
                },
              ),
            const Spacer(),
            if (tagLabel != null)
              _buildTag(tagLabel)
            else if (_currentPost['tag'] != null)
              _buildTag(_currentPost['tag']),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _currentPost['content'] ?? "",
          style: const TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Colors.black87,
          ),
        ),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildImageGrid(images.cast<String>()),
        ],
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildInteractionItem(
              _currentPost['isLiked'] == true
                  ? Icons.favorite
                  : Icons.favorite_border,
              (_currentPost['like_count'] ?? 0).toString(),
              _currentPost['isLiked'] == true
                  ? Colors.redAccent
                  : Colors.grey.shade600,
              _toggleLike,
            ),
            const SizedBox(width: 20),
            _buildInteractionItem(
              Icons.chat_bubble_outline,
              (_currentPost['comment_count'] ?? 0).toString(),
              Colors.grey.shade600,
              () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageGrid(List<String> images) {
    if (images.isEmpty) return const SizedBox.shrink();

    int crossAxisCount = images.length == 1
        ? 1
        : (images.length == 2 || images.length == 4 ? 2 : 3);
    double childAspectRatio = images.length == 1 ? 4 / 3 : 1.0;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            images[index],
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFFF5F5F5),
              child: const Icon(Icons.broken_image, color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCommentList() {
    if (_comments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            "暂无评论，快来抢沙发~",
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _comments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final comment = _comments[index];
        final bool cAnon = comment['is_anonymous'] ?? true;
        final cAuthor = comment['profiles'];

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAvatar(cAnon, cAuthor?['avatar_url'], size: 16),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          cAnon ? "神秘路人" : (cAuthor?['username'] ?? "路人"),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _formatDateTime(comment['created_at']),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      comment['content'] ?? "",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF5F5F5), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _commentController,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: "友善评论...",
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _submitComment,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.black87,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isAnon, String? url, {double size = 18}) {
    return CircleAvatar(
      radius: size,
      backgroundColor: const Color(0xFFF5F5F5),
      backgroundImage: (!isAnon && url != null) ? NetworkImage(url) : null,
      child: isAnon || url == null
          ? Icon(Icons.person, color: Colors.grey.shade400, size: size * 1.2)
          : null,
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        tag,
        style: TextStyle(
          fontSize: 11,
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w500,
        ),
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
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 4),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class ShareBottomSheet extends StatefulWidget {
  final Map<String, dynamic> post;

  const ShareBottomSheet({super.key, required this.post});

  @override
  State<ShareBottomSheet> createState() => ShareBottomSheetState();
}

class ShareBottomSheetState extends State<ShareBottomSheet> {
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

    try {
      final data = await supabase
          .from('conversation_participants')
          .select('conversation:conversations(*)')
          .eq('user_id', myId)
          .order('last_read_at', ascending: false)
          .limit(5);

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
      await supabase.from('messages').insert({
        'conversation_id': convId,
        'sender_id': myId,
        'message_type': 'post_share',
        'content': '[分享] ${widget.post['content'] ?? '帖子'}',
        'metadata': widget.post,
      });

      await supabase
          .from('conversations')
          .update({
            'last_message': '[分享] 帖子',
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
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "分享至",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 90,
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.grey,
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _recentConversations.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final item = _recentConversations[index];
                        final conv =
                            item['conversation'] as Map<String, dynamic>;
                        return _buildShareAvatar(
                          conv['name'] ?? '未知',
                          conv['avatar_url'] ?? '',
                          () => _shareToConversation(conv),
                        );
                      },
                    ),
            ),
            const Divider(height: 32, color: Color(0xFFF5F5F5)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionBtn(Icons.flag_outlined, "举报", () {}),
                _buildActionBtn(
                  Icons.thumb_down_off_alt_outlined,
                  "不喜欢",
                  () {},
                ),
                _buildActionBtn(Icons.link, "复制链接", () {}),
                _buildActionBtn(Icons.download_outlined, "保存图片", () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareAvatar(String name, String avatar, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFFF5F5F5),
            backgroundImage: avatar.startsWith('http')
                ? NetworkImage(avatar)
                : null,
            child: !avatar.startsWith('http')
                ? Icon(Icons.group, color: Colors.grey.shade400)
                : null,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 60,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Colors.black87),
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
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F5F5),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
