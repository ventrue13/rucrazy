import 'package:flutter/material.dart';

import '../services/auth.dart';
import '../module/meditation.dart';
import '../module/pets/pets.dart';
import '../module/mental/assessment.dart';
import '../widgets/crazy_ui.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late TabController _innerTabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // 关注, 发现
    _innerTabController = TabController(length: 3, vsync: this); // 推荐, 同城, 视频
  }

  @override
  void dispose() {
    _tabController.dispose();
    _innerTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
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
          dividerColor: Colors.transparent,
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          tabs: const [
            Tab(text: "关注"),
            Tab(text: "发现"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildFollowingPage(), _buildDiscoveryPage()],
      ),
    );
  }

  int _followingSubTabIndex = 0;

  Widget _buildFollowingPage() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _followingSubTabIndex = 0),
                child: _buildSubTab("全部", _followingSubTabIndex == 0),
              ),
              const SizedBox(width: 15),
              GestureDetector(
                onTap: () => setState(() => _followingSubTabIndex = 1),
                child: _buildSubTab("蜂友圈", _followingSubTabIndex == 1),
              ),
            ],
          ),
        ),
        Expanded(
          child: _followingSubTabIndex == 0
              ? _buildFollowingFeed(isMutualOnly: false)
              : _buildFollowingFeed(isMutualOnly: true),
        ),
      ],
    );
  }

  Widget _buildFollowingFeed({required bool isMutualOnly}) {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return const Center(child: Text("请先登录"));

    return StreamBuilder<dynamic>(
      stream: isMutualOnly
          ? supabase
                .rpc('get_mutual_follows', params: {'user_id': myId})
                .asStream()
          : supabase
                .from('follows')
                .stream(primaryKey: ['follower_id', 'following_id'])
                .eq('follower_id', myId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }
        final rawData = snapshot.data;
        final follows = (rawData is List)
            ? List<Map<String, dynamic>>.from(rawData)
            : <Map<String, dynamic>>[];
        if (follows.isEmpty) {
          return Center(child: Text(isMutualOnly ? "暂无互关好友" : "暂无关注"));
        }

        return ListView.builder(
          itemCount: follows.length,
          itemBuilder: (context, index) {
            final follow = follows[index];
            final targetId = follow['following_id'] ?? follow['id'];
            return FutureBuilder<Map<String, dynamic>?>(
              future: supabase
                  .from('profiles')
                  .select()
                  .eq('id', targetId)
                  .maybeSingle(),
              builder: (context, profSnap) {
                final profile = profSnap.data;
                if (profile == null) return const SizedBox();
                return ListTile(
                  leading: CrazyAvatar(
                    avatarUrl: profile['avatar_url'],
                    fallbackText: profile['username'] ?? '?',
                  ),
                  title: Text(profile['username'] ?? '未知用户'),
                  subtitle: Text(profile['bio'] ?? '这个用户很懒，什么都没写'),
                  trailing: const CrazyBadge(label: "已关注", color: Colors.grey),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSubTab(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.black : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.black54,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDiscoveryPage() {
    return Column(
      children: [
        TabBar(
          controller: _innerTabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.amber,
          indicatorSize: TabBarIndicatorSize.label,
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: "推荐"),
            Tab(text: "同城"),
            Tab(text: "视频"),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _innerTabController,
            children: [
              _buildGridView(),
              _buildDiscoveryFeed(category: 'nearby'),
              _buildDiscoveryFeed(category: 'video'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDiscoveryFeed({required String category}) {
    return StreamBuilder<dynamic>(
      stream: supabase
          .from('ququ_posts')
          .stream(primaryKey: ['id'])
          .eq('tag', category)
          .order('created_at', ascending: false)
          .limit(20),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }
        final rawData = snapshot.data;
        final posts = (rawData is List)
            ? List<Map<String, dynamic>>.from(rawData)
            : <Map<String, dynamic>>[];
        if (posts.isEmpty) {
          return Center(
            child: Text("暂无${category == 'video' ? '视频' : '同城'}内容"),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return CrazyCard(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post['content'] ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15),
                  ),
                  if (category == 'video') ...[
                    const SizedBox(height: 12),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_outline,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        post['created_at'] != null
                            ? _formatTime(DateTime.parse(post['created_at']))
                            : '',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite_border,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${post['like_count'] ?? 0}",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return "${diff.inMinutes}分钟前";
    if (diff.inHours < 24) return "${diff.inHours}小时前";
    return "${time.month}月${time.day}日";
  }

  Widget _buildGridView() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF2E0), Color(0xFFFDFDF0)],
          stops: [0.0, 0.3],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildTopBar(context),
              const SizedBox(height: 30),
              _buildHeader(),
              const SizedBox(height: 30),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.82,
                  children: [
                    _buildHealingCard(
                      context,
                      title: "电子宠物",
                      desc: "23,113 人坚持",
                      emoji: "🐹",
                      iconColor: const Color(0xFFFFF3E0),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PetsPage(),
                        ),
                      ),
                    ),
                    _buildHealingCard(
                      context,
                      title: "放松冥想",
                      desc: "44,658 人坚持",
                      emoji: "🧘‍♀️",
                      iconColor: const Color(0xFFE1F5FE),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MeditationPage(),
                        ),
                      ),
                    ),
                    _buildHealingCard(
                      context,
                      title: "心理测评",
                      desc: "19,525 人坚持",
                      emoji: "🧠",
                      iconColor: const Color(0xFFFFEBEE),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AssessmentPage(),
                        ),
                      ),
                    ),
                    _buildComingSoonCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 顶部操作栏
  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CrazyIconButton(
          icon: Icons.arrow_back_ios_new,
          onTap: () => Navigator.pop(context),
          size: 20,
        ),
        CrazyIconButton(
          icon: Icons.history_toggle_off_rounded,
          onTap: () {},
          size: 24,
        ),
      ],
    );
  }

  // 标题组件：改为图片中的“年度目标”风格
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "发现空间",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D2D2D),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB74D),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "2026",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "Explore Your Inner Peace",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // 修改后的功能卡片：去除黑边，改为圆润阴影风
  Widget _buildHealingCard(
    BuildContext context, {
    required String title,
    required String desc,
    required String emoji,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return CrazyCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black38,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: iconColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 36)),
            ),
          ),
          const Spacer(),
          // 模仿图片底部的“点击目标”标签
          CrazyBadge(
            label: "进入空间",
            color: const Color(0xFFD97706),
            fontSize: 10,
          ),
        ],
      ),
    );
  }

  // “敬请期待”卡片
  Widget _buildComingSoonCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          "敬请期待",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black12,
          ),
        ),
      ),
    );
  }
}
