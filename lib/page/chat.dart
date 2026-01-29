import 'package:flutter/material.dart';

import '../module/chat/bot.dart';
import '../module/chat/conversation.dart';
import '../module/treehole/treehole.dart';
import '../module/treehole/post.dart';
import '../data.dart';

class ChatPage extends StatefulWidget {
  final String initialActiveTab;
  const ChatPage({super.key, this.initialActiveTab = 'private'});

  @override
  State<ChatPage> createState() => ChatPageState();
}

class ChatPageState extends State<ChatPage> {
  bool _isFirstTime = true;
  late String _activeTab;

  // 用于手动触发刷新或本地状态暂存（针对置顶等即时操作）
  final Map<String, bool> _localPinnedStatus = {};
  final GlobalKey<TreeholeContentState> _treeholeKey =
      GlobalKey<TreeholeContentState>();

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialActiveTab;
  }

  // 允许外部通过 GlobalKey 控制切换 tab
  void activateTab(String tab) {
    if (!mounted) return;
    setState(() => _activeTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _isFirstTime ? _buildWelcomeView() : _buildListView(),
      ),
      floatingActionButton: _isFirstTime
          ? null
          : (_activeTab == 'feed'
                ? FloatingActionButton(
                    backgroundColor: Colors.black,
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PostPage(),
                        ),
                      );
                      // 刷新树洞列表
                      _treeholeKey.currentState?.fetchPosts();
                    },
                    child: const Icon(Icons.add),
                  )
                : null),
    );
  }

  // --- 视图 1：欢迎页 ---
  Widget _buildWelcomeView() {
    return SafeArea(
      key: const ValueKey("WelcomeView"),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("💬", style: TextStyle(fontSize: 80)),
            const SizedBox(height: 30),
            const Text(
              "“俺们山东话，拉呱就是唠嗑～”",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 50),
            _buildSelectionBtn(
              "专业发疯",
              () => setState(() => _isFirstTime = false),
            ),
            const SizedBox(height: 15),
            _buildSelectionBtn(
              "温暖疗愈",
              () => setState(() => _isFirstTime = false),
            ),
          ],
        ),
      ),
    );
  }

  // --- 视图 2：列表页 ---
  Widget _buildListView() {
    return SafeArea(
      key: const ValueKey("ListView"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Text(
                      "拉呱",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.chat_bubble_outline, size: 28),
                  ],
                ),
                IconButton(
                  onPressed: _showAddMenu,
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildTabItem(
                  "朋友圈",
                  _activeTab == "feed",
                  () => setState(() => _activeTab = "feed"),
                ),
                const SizedBox(width: 20),
                _buildTabItem(
                  "私聊",
                  _activeTab == "private",
                  () => setState(() => _activeTab = "private"),
                ),
                const SizedBox(width: 20),
                _buildTabItem(
                  "群聊",
                  _activeTab == "group",
                  () => setState(() => _activeTab = "group"),
                ),
                const SizedBox(width: 20),
                _buildTabItem(
                  "申请",
                  _activeTab == "request",
                  () => setState(() => _activeTab = "request"),
                ),
              ],
            ),
          ),
          const Divider(height: 40, thickness: 1, color: Color(0xFFEEEEEE)),
          Expanded(child: _buildCurrentList()),
        ],
      ),
    );
  }

  Widget _buildCurrentList() {
    switch (_activeTab) {
      case 'feed':
        return TreeholeContent(key: _treeholeKey);
      case "private":
        return _buildConversationList('private');
      case "group":
        return _buildConversationList('group');
      case "request":
        return _buildRequestList();
      default:
        return _buildConversationList('private');
    }
  }

  Widget _buildConversationList(String type) {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return const SizedBox();
    // 1) stream participant rows for current user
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

        // merge local optimistic pinned states
        final participants = pSnap.data!.map((item) {
          final convId = item['conversation_id'];
          if (_localPinnedStatus.containsKey(convId)) {
            return {...item, 'is_pinned': _localPinnedStatus[convId]};
          }
          return item;
        }).toList();

        // If no conversations yet
        if (participants.isEmpty) {
          if (type == 'private') {
            // show bot entry only for private
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _buildChatItem(
                    name: "卡皮巴拉",
                    msg: "今天情绪也很稳定呢...",
                    time: "12:00",
                    avatar: "🐹",
                    unreadCount: 0,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const ChatBotPage(name: "卡皮巴拉", avatar: "🐹"),
                      ),
                    ),
                    onLongPress: (_) {},
                  ),
                ),
              ],
            );
          }
          return _buildEmptyState("没有会话", "暂时没有会话，去添加好友吧~");
        }

        // collect conversation ids
        final convIds = participants
            .map((p) => p['conversation_id'] as String)
            .toSet()
            .toList();

        // 2) subscribe to conversations table and filter client-side by convIds
        final convStream = supabase
            .from('conversations')
            .stream(primaryKey: ['id'])
            .order('updated_at', ascending: false)
            .map(
              (data) => data.where((c) => convIds.contains(c['id'])).toList(),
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
            final convMap = {for (var c in convs) c['id'] as String: c};

            // build merged list
            final merged = participants.map((p) {
              final id = p['conversation_id'] as String;
              final conv = convMap[id] ?? {};
              return {
                'id': id,
                'is_pinned': p['is_pinned'] ?? false,
                'unread_count': p['unread_count'] ?? 0,
                'alias': p['alias'],
                'name':
                    p['alias'] ??
                    conv['name'] ??
                    (type == 'private' ? '私聊' : '群聊'),
                'avatar_url': conv['avatar_url'],
                'last_message': conv['last_message'],
                'updated_at': conv['updated_at'],
                'type': conv['type'] ?? type,
              };
            }).toList();

            // sort: pinned first, then updated_at desc
            merged.sort((a, b) {
              final aPinned = (a['is_pinned'] == true) ? 1 : 0;
              final bPinned = (b['is_pinned'] == true) ? 1 : 0;
              if (aPinned != bPinned) return bPinned.compareTo(aPinned);
              final aTime = a['updated_at'] != null
                  ? DateTime.parse(a['updated_at'])
                  : DateTime.fromMillisecondsSinceEpoch(0);
              final bTime = b['updated_at'] != null
                  ? DateTime.parse(b['updated_at'])
                  : DateTime.fromMillisecondsSinceEpoch(0);
              return bTime.compareTo(aTime);
            });

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: merged.length,
              itemBuilder: (context, index) {
                final item = merged[index];
                final conversationId = item['id'] as String;
                final isPinned = item['is_pinned'] == true;
                final unread = (item['unread_count'] ?? 0) as int;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _buildChatItem(
                    name: item['name'] as String,
                    msg: (item['last_message'] ?? '暂无消息') as String,
                    time: item['updated_at'] != null
                        ? _formatTime(DateTime.parse(item['updated_at']))
                        : '',
                    avatar:
                        item['avatar_url'] ??
                        (item['type'] == 'private' ? "👤" : "🔥"),
                    isPinned: isPinned,
                    unreadCount: unread,
                    alias: item['alias'] as String?,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ConversationPage(
                          name: item['name'] as String,
                          avatar:
                              item['avatar_url'] ??
                              (item['type'] == 'private' ? "👤" : "🔥"),
                          conversationId: conversationId,
                        ),
                      ),
                    ),
                    onLongPress: (details) =>
                        _showActionMenu(details, conversationId, isPinned),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // --- 交互菜单逻辑 (包含乐观更新) ---

  void _showActionMenu(
    LongPressStartDetails details,
    String conversationId,
    bool isPinned,
  ) {
    final myId = supabase.auth.currentUser!.id;
    final RelativeRect position = RelativeRect.fromLTRB(
      details.globalPosition.dx,
      details.globalPosition.dy,
      details.globalPosition.dx,
      details.globalPosition.dy,
    );

    showMenu(
      context: context,
      position: position,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(width: 2, color: Colors.black),
      ),
      items: [
        PopupMenuItem(
          value: 'pin',
          child: Row(
            children: [
              Icon(
                isPinned
                    ? Icons.vertical_align_bottom
                    : Icons.vertical_align_top,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isPinned ? "取消置顶" : "置顶会话",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 18),
              SizedBox(width: 8),
              Text(
                "删除对话",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    ).then((value) async {
      if (value == 'pin') {
        final newPinnedStatus = !isPinned;

        // 1. 乐观更新本地 UI
        setState(() {
          _localPinnedStatus[conversationId] = newPinnedStatus;
        });

        try {
          // 2. 更新数据库
          await supabase
              .from('conversation_participants')
              .update({'is_pinned': newPinnedStatus})
              .match({'conversation_id': conversationId, 'user_id': myId});

          // 3. 成功后清除本地缓存状态（让 Stream 的真实数据接管）
          Future.delayed(const Duration(seconds: 1), () {
            _localPinnedStatus.remove(conversationId);
          });
        } catch (e) {
          // 失败则回滚
          setState(() {
            _localPinnedStatus.remove(conversationId);
          });
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("置顶失败")));
          }
        }
      } else if (value == 'delete') {
        final confirm = await _showDeleteConfirm();
        if (confirm == true) {
          await supabase.from('conversation_participants').delete().match({
            'conversation_id': conversationId,
            'user_id': myId,
          });
        }
      }
    });
  }

  Future<bool?> _showDeleteConfirm() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("确认删除"),
        content: const Text("删除后将不再接收此对话的消息，确定吗？"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("确定", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- 基础组件 ---

  Widget _buildChatItem({
    required String name,
    required String msg,
    required String time,
    required String avatar,
    bool isPinned = false,
    int unreadCount = 0,
    String? alias,
    required VoidCallback onTap,
    required Function(LongPressStartDetails) onLongPress,
  }) {
    return GestureDetector(
      onTap: onTap,
      onLongPressStart: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // 置顶项增加淡背景色区别
          color: isPinned
              ? const Color(0xFFFDE047).withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: isPinned ? Border.all(color: Colors.black12, width: 1) : null,
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(width: 2.5, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(3, 3), color: Colors.black),
                ],
              ),
              alignment: Alignment.center,
              child: avatar.startsWith('http')
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        avatar,
                        fit: BoxFit.cover,
                        width: 60,
                        height: 60,
                      ),
                    )
                  : Text(avatar, style: const TextStyle(fontSize: 30)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (alias != null &&
                              alias.isNotEmpty &&
                              alias != name)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                "(${alias})",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (isPinned)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.push_pin,
                                size: 14,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            time,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (unreadCount > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                unreadCount > 99
                                    ? '99+'
                                    : unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionBtn(String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(String title, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isActive ? Colors.black : Colors.grey.shade400,
            ),
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 4,
              width: 30,
              color: Colors.black,
            ),
          if (!isActive) const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildRequestList() {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return const SizedBox();
    final stream = supabase
        .from('friend_requests')
        .stream(primaryKey: ['id'])
        .eq('receiver_id', myId)
        .order('created_at', ascending: false)
        .map(
          (data) => data.where((item) => item['status'] == 'pending').toList(),
        );

    return StreamBuilder<List<Map<String, dynamic>>>(
      key: const ValueKey("RequestList"),
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }
        if (snapshot.data!.isEmpty) {
          return _buildEmptyState("没有新请求", "暂时没有人加你好友哦~");
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, _) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final req = snapshot.data![index];
            return FutureBuilder<Map<String, dynamic>?>(
              future: supabase
                  .from('profiles')
                  .select()
                  .eq('id', req['sender_id'])
                  .maybeSingle(),
              builder: (context, profileSnap) {
                final profile = profileSnap.data;
                return _buildRequestItem(
                  requestId: req['id'],
                  name: profile?['username'] ?? "未知用户",
                  msg: "请求添加你为好友",
                  avatar: profile?['avatar_url'] ?? "👤",
                  senderId: req['sender_id'],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildRequestItem({
    required int requestId,
    required String name,
    required String msg,
    required String avatar,
    required String senderId,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 2, color: Colors.black),
      ),
      child: Row(
        children: [
          _buildSmallAvatar(avatar),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                Text(
                  msg,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _handleRequest(requestId, senderId, false),
            icon: const Icon(Icons.close, color: Colors.red),
          ),
          IconButton(
            onPressed: () => _handleRequest(requestId, senderId, true),
            icon: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallAvatar(String avatar) {
    return Container(
      width: 50,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(width: 1.5, color: Colors.black),
      ),
      child: avatar.startsWith('http')
          ? ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(avatar, fit: BoxFit.cover),
            )
          : Text(avatar, style: const TextStyle(fontSize: 24)),
    );
  }

  void _showAddMenu() =>
      showDialog(context: context, builder: (context) => _AddDialog());

  Future<void> _handleRequest(
    int requestId,
    String senderId,
    bool accept,
  ) async {
    final myId = supabase.auth.currentUser!.id;
    try {
      if (accept) {
        await supabase
            .from('friend_requests')
            .update({'status': 'accepted'})
            .eq('id', requestId);

        // fetch sender profile to populate conversation display name/avatar
        final profile = await supabase
            .from('profiles')
            .select('username, avatar_url')
            .eq('id', senderId)
            .maybeSingle();

        final convName = profile != null && profile['username'] != null
            ? profile['username']
            : '私聊';
        final convAvatar = profile != null ? profile['avatar_url'] : null;

        final convRes = await supabase
            .from('conversations')
            .insert({
              'type': 'private',
              'name': convName,
              if (convAvatar != null) 'avatar_url': convAvatar,
            })
            .select()
            .single();
        await supabase.from('conversation_participants').insert([
          {'conversation_id': convRes['id'], 'user_id': myId, 'role': 'member'},
          {
            'conversation_id': convRes['id'],
            'user_id': senderId,
            'role': 'member',
          },
        ]);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("已添加好友并开启会话！")));
        }
      } else {
        await supabase
            .from('friend_requests')
            .update({'status': 'rejected'})
            .eq('id', requestId);
      }
    } catch (e) {
      debugPrint("操作失败: $e");
    }
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("🕸️", style: TextStyle(fontSize: 60)),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          Text(subtitle, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.year == now.year &&
        time.month == now.month &&
        time.day == now.day) {
      return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
    }
    return "${time.month}/${time.day}";
  }
}

class _AddDialog extends StatefulWidget {
  @override
  State<_AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends State<_AddDialog> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isGroup = false;
  String? _statusMsg;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(width: 3, color: Colors.black),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "探索连接",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildTypeChip(
                  "找人",
                  !_isGroup,
                  () => setState(() => _isGroup = false),
                ),
                const SizedBox(width: 12),
                _buildTypeChip(
                  "找群",
                  _isGroup,
                  () => setState(() => _isGroup = true),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(width: 2, color: Colors.black),
              ),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: _isGroup ? "输入群聊ID..." : "输入用户UUID...",
                  border: InputBorder.none,
                ),
              ),
            ),
            if (_statusMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _statusMsg!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _performAction,
                child: const Text(
                  "发送请求 / 加入",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 2, color: Colors.black),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _performAction() async {
    final input = _searchCtrl.text.trim();
    if (input.isEmpty) return;
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;
    setState(() => _statusMsg = "处理中...");
    try {
      if (_isGroup) {
        await supabase.from('conversation_participants').insert({
          'conversation_id': input,
          'user_id': myId,
          'role': 'member',
        });
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("成功加入群聊！")));
        }
      } else {
        await supabase.from('friend_requests').insert({
          'sender_id': myId,
          'receiver_id': input,
          'status': 'pending',
        });
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("好友申请已发送！")));
        }
      }
    } catch (e) {
      setState(() => _statusMsg = "操作失败: 请检查ID是否正确");
    }
  }
}
