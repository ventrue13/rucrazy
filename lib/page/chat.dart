// import 'dart:math'; (unused now)
import 'package:flutter/material.dart';

import '../module/chat/bot.dart';
import '../module/chat/conversation.dart';
import '../data.dart';

class ChatPage extends StatefulWidget {
  final String initialActiveTab;
  const ChatPage({super.key, this.initialActiveTab = 'private'});

  @override
  State<ChatPage> createState() => ChatPageState();
}

class ChatPageState extends State<ChatPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // Random was previously used for placeholder tags; real profile data replaces it.

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialActiveTab == 'group' ? 1 : 0,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // 暴露给外部调用，保持与原有接口兼容
  void activateTab(String tab) {
    if (!mounted) return;
    if (tab == 'private') {
      _tabController.animateTo(0);
    } else if (tab == 'group') {
      _tabController.animateTo(1);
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
            Tab(text: "私聊"),
            Tab(text: "群聊"),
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
          _buildConversationList('private'),
          _buildConversationList('group'),
        ],
      ),
    );
  }

  Widget _buildConversationList(String type) {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return const SizedBox();

    final participantsStream = supabase
        .from('conversation_participants')
        .stream(primaryKey: ['conversation_id', 'user_id'])
        .eq('user_id', myId);

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: participantsStream,
      builder: (context, pSnap) {
        if (!pSnap.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }

        final participants = pSnap.data!;

        // 如果没有会话，且是私聊，显示机器人卡皮巴拉
        if (participants.isEmpty) {
          if (type == 'private') {
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildChatItem(
                  name: "卡皮巴拉",
                  msg: "今天情绪也很稳定呢...",
                  time: "刚刚",
                  avatar: "🐹",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const ChatBotPage(name: "卡皮巴拉", avatar: "🐹"),
                    ),
                  ),
                ),
              ],
            );
          }
          return _buildEmptyState();
        }

        final convIds = participants
            .map((p) => p['conversation_id'] as String)
            .toList();

        final convStream = supabase
            .from('conversations')
            .stream(primaryKey: ['id'])
            .order('updated_at', ascending: false)
            .map(
              (data) => data
                  .where(
                    (c) =>
                        convIds.contains(c['id']) &&
                        (c['type'] ?? 'private') == type,
                  )
                  .toList(),
            );

        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: convStream,
          builder: (context, cSnap) {
            if (!cSnap.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.black),
              );
            }

            final convs = cSnap.data!;
            if (convs.isEmpty && type == 'private') {
              return ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  _buildChatItem(
                    name: "卡皮巴拉",
                    msg: "今天情绪也很稳定呢...",
                    time: "刚刚",
                    avatar: "🐹",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const ChatBotPage(name: "卡皮巴拉", avatar: "🐹"),
                      ),
                    ),
                  ),
                ],
              );
            }
            // We need to fetch other participants' profiles to display real names/avatars
            return FutureBuilder<Map<String, Map<String, dynamic>>>(
              future: _fetchProfilesForConversations(convs, participants, myId),
              builder: (context, profSnap) {
                final profileMap = profSnap.data ?? {};

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: convs.length,
                  separatorBuilder: (context, index) => const Divider(
                    height: 1,
                    indent: 80, // 头像宽度后的偏移
                    endIndent: 16,
                    color: Color(0xFFF0F0F0),
                  ),
                  itemBuilder: (context, index) {
                    final item = convs[index];
                    final pData = participants.firstWhere(
                      (p) => p['conversation_id'] == item['id'],
                      orElse: () => <String, dynamic>{},
                    );

                    String displayName =
                        item['name'] ?? (type == 'private' ? '私聊' : '群聊');
                    String displayAvatar =
                        item['avatar_url'] ?? (type == 'private' ? '👤' : '🔥');
                    Map<String, dynamic>? otherProfile = profileMap[item['id']];
                    if (otherProfile != null) {
                      displayName =
                          pData['alias'] ??
                          otherProfile['username'] ??
                          displayName;
                      displayAvatar =
                          otherProfile['avatar_url'] ?? displayAvatar;
                    } else if (type == 'private') {
                      // fallback: try to use item.name/avatar if present
                      displayName = pData['alias'] ?? (item['name'] ?? '私聊');
                    }

                    final lastMsg = (item['last_message'] ?? '暂无消息') as String;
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
                        // navigate to conversation; ensure it exists
                        final convId = item['id'] as String;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ConversationPage(
                              name: displayName,
                              avatar: displayAvatar,
                              conversationId: convId,
                            ),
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
      },
    );
  }

  /// Fetch other participants' profiles for given conversations.
  /// Returns a map of conversation_id -> profile map (other participant)
  Future<Map<String, Map<String, dynamic>>> _fetchProfilesForConversations(
    List<Map<String, dynamic>> convs,
    List<Map<String, dynamic>> participants,
    String myId,
  ) async {
    try {
      final convIds = convs.map((c) => c['id'] as String).toList();
      if (convIds.isEmpty) return {};

      // fetch participants in these conversations excluding current user
      final idsQuoted = convIds.map((e) => '"$e"').join(',');
      final cpResp = await supabase
          .from('conversation_participants')
          .select('conversation_id,user_id')
          .filter('conversation_id', 'in', '($idsQuoted)')
          .neq('user_id', myId);

      final List cpRows = List<Map<String, dynamic>>.from(
        cpResp as List<dynamic>,
      );
      final Map<String, String> convToOtherUser = {};
      final Set<String> userIds = {};

      for (final row in cpRows) {
        final convId = row['conversation_id'] as String;
        final userId = row['user_id'] as String;
        convToOtherUser[convId] = userId;
        userIds.add(userId);
      }

      if (userIds.isEmpty) return {};

      // fetch profiles
      final uidList = userIds.map((e) => '"$e"').join(',');
      final profResp = await supabase
          .from('profiles')
          .select('id,username,avatar_url,gender,birthday')
          .filter('id', 'in', '($uidList)');

      final List profRows = List<Map<String, dynamic>>.from(
        profResp as List<dynamic>,
      );
      final Map<String, Map<String, dynamic>> idToProfile = {};
      for (final p in profRows) {
        idToProfile[p['id'] as String] = Map<String, dynamic>.from(p as Map);
      }

      final Map<String, Map<String, dynamic>> convProfileMap = {};
      convToOtherUser.forEach((convId, userId) {
        if (idToProfile.containsKey(userId)) {
          convProfileMap[convId] = idToProfile[userId]!;
        }
      });

      return convProfileMap;
    } catch (e) {
      debugPrint('Failed to fetch profiles for convs: $e');
      return {};
    }
  }

  Widget _buildChatItem({
    required String name,
    required String msg,
    required String time,
    required String avatar,
    required VoidCallback onTap,
    Map<String, dynamic>? profile,
  }) {
    // Use real profile data when available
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

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 左侧：头像及下方标签
            Column(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFF5F5F5),
                  backgroundImage: avatar.startsWith('http')
                      ? NetworkImage(avatar)
                      : null,
                  child: !avatar.startsWith('http')
                      ? Text(avatar, style: const TextStyle(fontSize: 24))
                      : null,
                ),
                const SizedBox(height: 6),
                // 胶囊标签栏 (显示真实性别/年龄)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (genderIcon != null && age != null)
                      _buildTag(
                        "$genderIcon $age",
                        genderColor,
                        genderTextColor,
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(width: 16),
            // 中间：姓名与消息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    msg,
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // 右侧：时间
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: FontWeight.bold,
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
