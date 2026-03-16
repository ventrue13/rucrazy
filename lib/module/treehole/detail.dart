import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/auth.dart';
import '../../services/social.dart';
import '../chat/conversation.dart';
import '../../services/chat.dart';
import '../../widgets/crazy_ui.dart';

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
  bool _isAnonymousComment = false;
  final TextEditingController _commentController = TextEditingController();

  int? _replyingToCommentId;
  String? _replyingToUsername;

  // Local cache to track friend requests sent in this session
  final Map<String, bool> _sentFriendRequests = {};

  @override
  void initState() {
    super.initState();
    _currentPost = widget.post;
    _fetchComments();
  }

  // 1. User Profile Dialog
  void _showUserProfile(Map<String, dynamic> profile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CrazyAvatar(
              avatarUrl: profile['avatar_url'],
              fallbackText: profile['username'],
              size: 80,
            ),
            const SizedBox(height: 16),
            Text(
              profile['username'] ?? "神秘路人",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              profile['bio'] ?? "这个家伙很懒...",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Builder(
              builder: (context) {
                final receiverId = profile['id']?.toString();
                final alreadySent =
                    receiverId != null &&
                    _sentFriendRequests[receiverId] == true;

                // Don't show add friend if it's yourself
                final myId = supabase.auth.currentUser?.id;
                if (myId == receiverId) return const SizedBox.shrink();

                return CrazyButton(
                  onTap: alreadySent
                      ? () {}
                      : () async {
                          if (myId == null || receiverId == null) return;

                          Navigator.pop(context); // close profile dialog
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.showSnackBar(
                            const SnackBar(content: Text("发送中...")),
                          );

                          final result = await SocialService.sendFriendRequest(
                            senderId: myId,
                            receiverId: receiverId,
                          );

                          setState(() {
                            if (result != "发送失败，请稍后重试") {
                              _sentFriendRequests[receiverId] = true;
                            }
                          });
                          messenger.showSnackBar(
                            SnackBar(content: Text(result)),
                          );
                        },
                  color: alreadySent ? Colors.grey.shade200 : Colors.black,
                  padding: 14,
                  child: Center(
                    child: Text(
                      alreadySent ? '已发送' : '添加好友',
                      style: TextStyle(
                        color: alreadySent ? Colors.grey : Colors.white,
                        fontWeight: FontWeight.w600,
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

  String _formatDateTime(String? timestamp) {
    if (timestamp == null) return "";
    final date = DateTime.parse(timestamp).toLocal();
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return "刚刚";
    if (diff.inHours < 1) return "${diff.inMinutes}分钟前";
    if (diff.inDays < 1) return "${diff.inHours}小时前";
    if (diff.inDays < 7) return "${diff.inDays}天前";
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  Future<void> _fetchComments() async {
    try {
      final myId = supabase.auth.currentUser?.id;
      final data = await supabase
          .from('post_comments')
          .select(
            '*, profiles!post_comments_user_id_fkey(*), post_comment_likes(user_id)',
          )
          .eq('post_id', _currentPost['id'])
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _comments = List<Map<String, dynamic>>.from(data).map((c) {
            final List likes = c['post_comment_likes'] ?? [];
            final isLiked =
                myId != null && likes.any((l) => l['user_id'] == myId);
            return {...c, "isLiked": isLiked};
          }).toList();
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
          .from('post_main')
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
      final myId = supabase.auth.currentUser!.id;
      final insertData = {
        'post_id': _currentPost['id'],
        'user_id': myId,
        'content': text,
        'is_anonymous': _isAnonymousComment,
      };

      if (_replyingToCommentId != null) {
        insertData['parent_id'] = _replyingToCommentId;
      }

      await supabase.from('post_comments').insert(insertData);

      _commentController.clear();
      if (!mounted) return;

      setState(() {
        _replyingToCommentId = null;
        _replyingToUsername = null;
        _isAnonymousComment = false; // 重置匿名状态
      });

      FocusScope.of(context).unfocus();

      final newCommentCount = (_currentPost['comment_count'] ?? 0) + 1;
      await supabase
          .from('post_main')
          .update({'comment_count': newCommentCount})
          .eq('id', _currentPost['id']);

      setState(() {
        _currentPost['comment_count'] = newCommentCount;
      });

      _fetchComments();
    } catch (e) {
      if (!mounted) return;
      debugPrint("Submit comment error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("评论失败: $e")));
    }
  }

  Future<void> _toggleCommentLike(Map<String, dynamic> comment) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    final commentId = comment['id'];
    final bool isLiked = comment['isLiked'] ?? false;
    final int currentCount = comment['like_count'] ?? 0;
    final int nextCount = isLiked ? (currentCount - 1) : (currentCount + 1);

    setState(() {
      comment['isLiked'] = !isLiked;
      comment['like_count'] = nextCount;
    });

    try {
      if (isLiked) {
        await supabase.from('post_comment_likes').delete().match({
          'comment_id': commentId,
          'user_id': myId,
        });
      } else {
        await supabase.from('post_comment_likes').insert({
          'comment_id': commentId,
          'user_id': myId,
        });
      }
      await supabase
          .from('post_comments')
          .update({'like_count': nextCount})
          .eq('id', commentId);
    } catch (e) {
      debugPrint("Toggle comment like error: $e");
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
      leading: Center(
        child: CrazyIconButton(
          icon: Icons.arrow_back_ios_new,
          onTap: () => Navigator.pop(context, _currentPost),
          size: 18,
        ),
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
        CrazyIconButton(
          icon: Icons.more_horiz,
          onTap: _showShareModal,
          size: 20,
        ),
        const SizedBox(width: 16),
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
          age =
              now.year -
              bd.year -
              ((now.month < bd.month ||
                      (now.month == bd.month && now.day < bd.day))
                  ? 1
                  : 0);
        }
      } catch (_) {}
      tagLabel =
          ((genderSymbol.isNotEmpty ? '$genderSymbol ' : '') +
                  (age != null ? age.toString() : ''))
              .trim();
      if (tagLabel == '') tagLabel = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: isAnon ? null : () => _showUserProfile(author),
              child: CrazyAvatar(
                avatarUrl: !isAnon
                    ? (author != null ? author['avatar_url'] : null)
                    : null,
                fallbackText: isAnon
                    ? "👤"
                    : (author != null ? author['username'] : null),
                size: 40,
              ),
            ),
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
              CrazyIconButton(
                icon: Icons.chat_bubble_outline,
                onTap: () async {
                  final targetId = author!['id'] as String;
                  final convId =
                      await ChatService.getOrCreatePrivateConversation(
                        targetId,
                      );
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
                size: 20,
              ),
            const SizedBox(width: 8),
            if (tagLabel != null)
              CrazyBadge(label: tagLabel, color: Colors.green)
            else if (_currentPost['tag'] != null)
              CrazyBadge(label: _currentPost['tag'], color: Colors.blue),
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
        final imageUrl = images[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    FullScreenImagePage(images: images, initialIndex: index),
              ),
            );
          },
          child: Hero(
            tag: imageUrl,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFFF5F5F5),
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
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

    // 只显示顶级评论，子评论会嵌套
    final topLevelComments = _comments
        .where((c) => c['parent_id'] == null)
        .toList();

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: topLevelComments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final comment = topLevelComments[index];
        final bool cAnon = comment['is_anonymous'] ?? false;
        final cAuthor = comment['profiles'];
        final subComments = _comments
            .where((c) => c['parent_id'] == comment['id'])
            .toList();

        return Column(
          children: [
            _buildCommentItem(comment, cAnon, cAuthor),
            if (subComments.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 44, top: 12),
                child: Column(
                  children: subComments.map((sub) {
                    final bool sAnon = sub['is_anonymous'] ?? false;
                    final sAuthor = sub['profiles'];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: _buildCommentItem(
                        sub,
                        sAnon,
                        sAuthor,
                        isSub: true,
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCommentItem(
    Map<String, dynamic> comment,
    bool cAnon,
    dynamic cAuthor, {
    bool isSub = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: cAnon ? null : () => _showUserProfile(cAuthor),
          child: CrazyAvatar(
            avatarUrl: !cAnon
                ? (cAuthor != null ? cAuthor['avatar_url'] : null)
                : null,
            fallbackText: cAnon
                ? "👤"
                : (cAuthor != null ? cAuthor['username'] : null),
            size: isSub ? 28 : 36,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    cAnon ? "神秘路人" : (cAuthor?['username'] ?? "路人"),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isSub ? 13 : 14,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDateTime(comment['created_at']),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _replyingToCommentId = comment['id'];
                    _replyingToUsername = cAnon
                        ? "神秘路人"
                        : (cAuthor?['username'] ?? "路人");
                  });
                },
                child: Text(
                  comment['content'] ?? "",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleCommentLike(comment),
                    child: Row(
                      children: [
                        Icon(
                          comment['isLiked'] == true
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 14,
                          color: comment['isLiked'] == true
                              ? Colors.redAccent
                              : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          (comment['like_count'] ?? 0).toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: comment['isLiked'] == true
                                ? Colors.redAccent
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _replyingToCommentId = comment['id'];
                        _replyingToUsername = cAnon
                            ? "神秘路人"
                            : (cAuthor?['username'] ?? "路人");
                      });
                    },
                    child: const Text(
                      "回复",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
        border: Border(top: BorderSide(color: Color(0xFFF3F4F6), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_replyingToCommentId != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Text(
                    "回复 @$_replyingToUsername",
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _replyingToCommentId = null;
                        _replyingToUsername = null;
                      });
                    },
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              StatefulBuilder(
                builder: (context, setInternalState) {
                  return GestureDetector(
                    onTap: () {
                      setInternalState(() {
                        _isAnonymousComment = !_isAnonymousComment;
                      });
                      setState(() {}); // 同步到外部状态
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Icon(
                            _isAnonymousComment
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            size: 18,
                            color: _isAnonymousComment
                                ? Colors.blue
                                : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            "匿名",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _commentController,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: _replyingToCommentId != null
                          ? "回复内容..."
                          : "友善评论...",
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              CrazyIconButton(
                icon: Icons.send_rounded,
                onTap: _submitComment,
                bgColor: Colors.black,
                iconColor: Colors.white,
                size: 18,
              ),
            ],
          ),
        ],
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

class FullScreenImagePage extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const FullScreenImagePage({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullScreenImagePage> createState() => _FullScreenImagePageState();
}

class _FullScreenImagePageState extends State<FullScreenImagePage> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                return Hero(
                  tag: widget.images[index],
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Center(
                      child: Image.network(
                        widget.images[index],
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.images.length > 1)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${_currentIndex + 1} / ${widget.images.length}",
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: CrazyIconButton(
              icon: Icons.close,
              onTap: () => Navigator.pop(context),
              bgColor: Colors.black.withValues(alpha: 0.3),
              iconColor: Colors.white,
              size: 20,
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
