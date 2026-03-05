import 'dart:math';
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
  final Random _random = Random();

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

                return _buildChatItem(
                  name:
                      pData['alias'] ??
                      item['name'] ??
                      (type == 'private' ? '私聊' : '群聊'),
                  msg: (item['last_message'] ?? '暂无消息') as String,
                  time: item['updated_at'] != null
                      ? _formatTime(DateTime.parse(item['updated_at']))
                      : '',
                  avatar:
                      item['avatar_url'] ?? (type == 'private' ? "👤" : "🔥"),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ConversationPage(
                        name: item['name'] ?? '对话',
                        avatar:
                            item['avatar_url'] ??
                            (type == 'private' ? "👤" : "🔥"),
                        conversationId: item['id'],
                      ),
                    ),
                  ),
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
  }) {
    // 随机生成性别和年龄用于硬编码展示
    final isMale = _random.nextBool();
    final age = 20 + _random.nextInt(15);
    final genderColor = isMale
        ? const Color(0xFFE0F2FE)
        : const Color(0xFFFCE7F3);
    final genderTextColor = isMale ? Colors.blue : Colors.pinkAccent;
    final genderIcon = isMale ? "♂" : "♀";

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
                // 胶囊标签栏
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTag("$genderIcon $age", genderColor, genderTextColor),
                    const SizedBox(width: 4),
                    if (_random.nextBool()) // 随机显示相机图标
                      _buildTag("📷", const Color(0xFFFEF9C3), Colors.orange),
                    if (_random.nextBool()) // 随机显示星星图标
                      _buildTag("⭐", const Color(0xFFFEF9C3), Colors.orange),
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
