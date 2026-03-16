import 'package:flutter/material.dart';

import '../module/chat/bot.dart';
import '../module/chat/conversation.dart';
import '../module/chat/add_friend.dart';
import '../module/chat/create_group.dart';
import '../module/chat/friend_requests.dart';
import '../services/auth.dart';
import '../services/chat.dart';
import '../services/social.dart';
import '../widgets/crazy_ui.dart';

class ChatPage extends StatefulWidget {
  final String initialActiveTab;
  const ChatPage({super.key, this.initialActiveTab = 'private'});

  @override
  State<ChatPage> createState() => ChatPageState();
}

class ChatPageState extends State<ChatPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialActiveTab == 'group' ? 1 : 0,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void activateTab(String tab) {
    if (!mounted) return;
    if (tab == 'private') {
      _tabController.animateTo(0);
    } else if (tab == 'group') {
      _tabController.animateTo(1);
    } else if (tab == 'buddy') {
      _tabController.animateTo(2);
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
        leading: Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(
                Icons.notifications_outlined,
                color: Colors.black,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FriendRequestsPage(),
                ),
              ),
            ),
            StreamBuilder<int>(
              stream: SocialService.pendingRequestsCountStream(),
              builder: (context, snapshot) {
                final count = snapshot.data ?? 0;
                if (count == 0) return const SizedBox();
                return Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ],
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
            Tab(text: "私聊"),
            Tab(text: "群聊"),
            Tab(text: "搭子"),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.black),
            onPressed: () => _showAddMenu(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildConversationList('private'),
          _buildConversationList('group'),
          _buildBuddyMatching(),
        ],
      ),
    );
  }

  void _showAddMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildMenuItem(Icons.person_add_outlined, "添加好友", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddFriendPage()),
              );
            }),
            const Divider(),
            _buildMenuItem(Icons.group_add_outlined, "发起群聊", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateGroupPage(),
                ),
              );
            }),
            const Divider(),
            _buildMenuItem(Icons.smart_toy_outlined, "与 AI 对话", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const ChatBotPage(name: "卡皮巴拉", avatar: "🐹"),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: onTap,
    );
  }

  Widget _buildBuddyMatching() {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return const SizedBox();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: ChatService.getMatchingStream(myId),
      builder: (context, snap) {
        final matches = snap.data ?? [];
        final isSearching =
            matches.isNotEmpty && matches.first['status'] == 'searching';
        final hasMatch =
            matches.isNotEmpty && matches.first['status'] == 'matched';

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSearching)
                const SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    color: Colors.amber,
                    strokeWidth: 8,
                  ),
                )
              else
                const Icon(
                  Icons.people_alt_outlined,
                  size: 80,
                  color: Colors.amber,
                ),
              const SizedBox(height: 24),
              Text(
                isSearching ? "正在寻找发疯搭子..." : "寻找你的发疯搭子",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isSearching ? "匹配过程可能需要一点时间，请耐心等待~" : "不管是饭搭子还是疯搭子，这里都有！",
                style: const TextStyle(color: Colors.grey, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () async {
                  if (isSearching) {
                    await ChatService.cancelMatching(myId);
                  } else {
                    await ChatService.startMatching(myId, "疯搭子");
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSearching ? Colors.grey : Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  isSearching ? "取消匹配" : "立即开始匹配",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (hasMatch) ...[
                const SizedBox(height: 16),
                const Text(
                  "匹配成功！快去私聊看看吧~",
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildConversationList(String type) {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return const SizedBox();

    Future<void> handleRefresh() async {
      setState(() {});
      await Future.delayed(const Duration(milliseconds: 500));
    }

    return StreamBuilder<int>(
      stream: Stream.periodic(const Duration(seconds: 30), (i) => i),
      builder: (context, _) {
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: ChatService.getParticipantsStream(myId),
          builder: (context, pSnap) {
            if (!pSnap.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.black),
              );
            }

            final participants = pSnap.data!;
            if (participants.isEmpty) {
              return RefreshIndicator(
                color: Colors.amber,
                onRefresh: handleRefresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    ),
                  ],
                ),
              );
            }

            final convIds = participants
                .map((p) => p['chat_id'] as String)
                .toList();

            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: ChatService.getChatsStream(chatIds: convIds, type: type),
              builder: (context, cSnap) {
                if (!cSnap.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  );
                }

                final convs = cSnap.data!;
                if (convs.isEmpty) {
                  return RefreshIndicator(
                    color: Colors.amber,
                    onRefresh: handleRefresh,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyState(),
                        ),
                      ],
                    ),
                  );
                }

                return FutureBuilder<Map<String, Map<String, dynamic>>>(
                  future: ChatService.fetchProfilesForChats(
                    convs,
                    participants,
                    myId,
                  ),
                  builder: (context, profSnap) {
                    final profileMap = profSnap.data ?? {};

                    return RefreshIndicator(
                      color: Colors.amber,
                      onRefresh: handleRefresh,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        itemCount: convs.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          indent: 80,
                          endIndent: 16,
                          color: Color(0xFFF0F0F0),
                        ),
                        itemBuilder: (context, index) {
                          final item = convs[index];
                          final pData = participants.firstWhere(
                            (p) => p['chat_id'] == item['id'],
                            orElse: () => <String, dynamic>{},
                          );

                          String displayName =
                              item['name'] ?? (type == 'private' ? '私聊' : '群聊');
                          String displayAvatar =
                              item['avatar_url'] ??
                              (type == 'private' ? '👤' : '🔥');
                          Map<String, dynamic>? otherProfile =
                              profileMap[item['id']];
                          if (otherProfile != null) {
                            displayName =
                                pData['alias'] ??
                                otherProfile['username'] ??
                                displayName;
                            displayAvatar =
                                otherProfile['avatar_url'] ?? displayAvatar;
                          } else if (type == 'private') {
                            displayName =
                                pData['alias'] ?? (item['name'] ?? '私聊');
                          }

                          final lastMsg =
                              (item['last_message'] ?? '暂无消息') as String;
                          final time = item['updated_at'] != null
                              ? _formatTime(DateTime.parse(item['updated_at']))
                              : '';

                          return _buildChatItem(
                            name: displayName,
                            msg: lastMsg,
                            time: time,
                            avatar: displayAvatar,
                            profile: otherProfile,
                            onTap: () async {
                              final convId = item['id'] as String;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ConversationPage(
                                    name: displayName,
                                    avatar: displayAvatar,
                                    chatId: convId,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildChatItem({
    required String name,
    required String msg,
    required String time,
    required String avatar,
    required VoidCallback onTap,
    Map<String, dynamic>? profile,
  }) {
    bool? isMale;
    int? age;
    String? genderIcon;
    Color genderColor = const Color(0xFFF5F5F5);
    Color genderTextColor = Colors.grey;

    if (profile != null) {
      final g = (profile['gender'] ?? '').toString().toLowerCase();
      if (g == 'male' || g == 'm' || g == '男' || g == '♂') {
        isMale = true;
      } else if (g == 'female' || g == 'f' || g == '女' || g == '♀') {
        isMale = false;
      }

      final bday = profile['birthday'];
      if (bday != null) {
        try {
          final bd = DateTime.parse(bday.toString());
          final now = DateTime.now();
          age =
              now.year -
              bd.year -
              ((now.month < bd.month ||
                      (now.month == bd.month && now.day < bd.day))
                  ? 1
                  : 0);
        } catch (_) {}
      }

      if (isMale == true) {
        genderIcon = '♂';
        genderColor = const Color(0xFFE0F2FE);
        genderTextColor = Colors.blue;
      } else if (isMale == false) {
        genderIcon = '♀';
        genderColor = const Color(0xFFFCE7F3);
        genderTextColor = Colors.pinkAccent;
      }
    }

    return CrazyCard(
      onTap: onTap,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      borderRadius: 12,
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CrazyAvatar(avatarUrl: avatar, fallbackText: avatar, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (genderIcon != null && age != null)
                      _buildTag(
                        "$genderIcon $age",
                        genderColor,
                        genderTextColor,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  msg,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black45,
                    fontWeight: FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black26,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 60, color: Colors.grey),
          SizedBox(height: 16),
          Text("暂无消息", style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return m <= 0 ? "刚刚" : "${m}m";
    }
    if (diff.inHours < 24) return "${diff.inHours}h";
    if (diff.inDays < 30) return "${diff.inDays}d";
    return "${time.month}/${time.day}";
  }
}
