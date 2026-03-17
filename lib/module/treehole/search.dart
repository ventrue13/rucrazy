import 'package:flutter/material.dart';
import '../../services/auth.dart';
import '../../widgets/user_profile_card.dart';
import 'detail.dart';

class TreeholeSearchPage extends StatefulWidget {
  const TreeholeSearchPage({super.key});

  @override
  State<TreeholeSearchPage> createState() => _TreeholeSearchPageState();
}

class _TreeholeSearchPageState extends State<TreeholeSearchPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _postResults = [];
  List<Map<String, dynamic>> _userResults = [];
  bool _isSearching = false;
  String _filter = "最新"; // 最新, 最热

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);

    try {
      // 搜索用户
      final userRes = await supabase
          .from('profiles')
          .select()
          .or('username.ilike.%$query%,custom_id.ilike.%$query%')
          .limit(20);

      // 搜索帖子
      var postQuery = supabase
          .from('post_main')
          .select('*, profiles!post_main_user_id_fkey(*), post_likes(user_id)')
          .ilike('content', '%$query%');

      dynamic finalPostQuery;
      if (_filter == "最热") {
        finalPostQuery = postQuery
            .order('like_count', ascending: false)
            .order('created_at', ascending: false);
      } else {
        finalPostQuery = postQuery.order('created_at', ascending: false);
      }

      final postRes = await finalPostQuery.limit(50);

      if (mounted) {
        final userId = supabase.auth.currentUser?.id;
        setState(() {
          _userResults = List<Map<String, dynamic>>.from(userRes);
          _postResults = List<Map<String, dynamic>>.from(postRes).map((post) {
            final List likes = post['post_likes'] ?? [];
            final isLiked =
                userId != null && likes.any((l) => l['user_id'] == userId);
            return {...post, "isLiked": isLiked};
          }).toList();
          _isSearching = false;
        });
      }
    } catch (e) {
      debugPrint("搜索失败: $e");
      if (mounted) setState(() => _isSearching = false);
    }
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
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _performSearch(),
            decoration: const InputDecoration(
              hintText: "搜索帖子、疯友ID或网名",
              hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
              prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.amber,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: "帖子"),
            Tab(text: "用户"),
          ],
        ),
      ),
      body: _isSearching
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : TabBarView(
              controller: _tabController,
              children: [_buildPostResults(), _buildUserResults()],
            ),
    );
  }

  Widget _buildPostResults() {
    if (_postResults.isEmpty && !_isSearching) {
      return _buildEmptyState();
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _buildFilterChip("最新"),
              const SizedBox(width: 8),
              _buildFilterChip("最热"),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _postResults.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, color: Color(0xFFF0F0F0)),
            itemBuilder: (context, index) =>
                _buildPostItem(_postResults[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label) {
    final isActive = _filter == label;
    return GestureDetector(
      onTap: () {
        if (_filter != label) {
          setState(() => _filter = label);
          _performSearch();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? Colors.black : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black54,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildPostItem(Map<String, dynamic> post) {
    final author = post['profiles'];
    final authorName = post['is_anonymous'] == true
        ? "神秘路人"
        : (author?['username'] ?? "路人");

    final List<dynamic> images = post['images'] ?? [];
    Widget? thumbnail;
    if (images.isNotEmpty) {
      thumbnail = Container(
        width: 64,
        height: 64,
        margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[200],
          image: DecorationImage(
            image: NetworkImage(images[0]),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PostDetailPage(post: post)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post['content'] ?? "",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        authorName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.favorite_border,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${post['like_count'] ?? 0}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (thumbnail != null) thumbnail,
          ],
        ),
      ),
    );
  }

  Widget _buildUserResults() {
    if (_userResults.isEmpty && !_isSearching) {
      return _buildEmptyState();
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _userResults.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
      itemBuilder: (context, index) {
        final user = _userResults[index];
        return ListTile(
          onTap: () => UserProfileCard.show(context, user['id']),
          leading: CircleAvatar(
            backgroundImage: user['avatar_url'] != null
                ? NetworkImage(user['avatar_url'])
                : null,
            child: user['avatar_url'] == null ? const Icon(Icons.person) : null,
          ),
          title: Text(user['username'] ?? "未知用户"),
          subtitle: Text(
            "ID: ${user['custom_id'] ?? '无'} | ${user['bio'] ?? '暂无简介'}",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("换个词试试吧", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
