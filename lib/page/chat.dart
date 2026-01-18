import 'package:flutter/material.dart';

import '../module/chat/bot.dart';
import '../model/chat_models.dart';
import '../data.dart'; // 假定此处包含全局 supabase 实例

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // 状态控制：是否是第一次进入
  bool _isFirstTime = true;
  // 状态控制：当前选中的分栏 ("private", "group", "request")
  String _activeTab = "private";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0), // 统一米黄色背景
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _isFirstTime ? _buildWelcomeView() : _buildListView(),
      ),
    );
  }

  // --- 视图 1：首次进入的欢迎页 ---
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
            const SizedBox(height: 15),
            const Text(
              "在这里，您可以和任何有趣的灵魂开启对话。",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "选择对话风格",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 20),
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

  // --- 视图 2：消息列表页 ---
  Widget _buildListView() {
    return SafeArea(
      key: const ValueKey("ListView"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏 + 右上角加号
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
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
                // 新增：右上角添加按钮
                IconButton(
                  onPressed: _showAddMenu,
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          // 顶部分栏 Tab 切换
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildTabItem("私聊", _activeTab == "private", () {
                  setState(() => _activeTab = "private");
                }),
                const SizedBox(width: 20),
                _buildTabItem("群聊", _activeTab == "group", () {
                  setState(() => _activeTab = "group");
                }),
                const SizedBox(width: 20),
                // 新增：好友申请 Tab
                _buildTabItem("申请", _activeTab == "request", () {
                  setState(() => _activeTab = "request");
                }),
              ],
            ),
          ),
          const Divider(height: 40, thickness: 1, color: Color(0xFFEEEEEE)),
          // 动态列表内容
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildCurrentList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentList() {
    switch (_activeTab) {
      case "private":
        return _buildPrivateList();
      case "group":
        return _buildGroupList();
      case "request":
        return _buildRequestList(); // 新增
      default:
        return _buildPrivateList();
    }
  }

  // --- 列表子项渲染 ---

  // 1. 私聊列表
  Widget _buildPrivateList() {
    final stream = supabase
        .from('conversations')
        .stream(primaryKey: ['id'])
        .eq('type', 'private')
        .order('updated_at', ascending: false);

    return StreamBuilder<List<Map<String, dynamic>>>(
      key: const ValueKey("PrivateList"),
      stream: stream,
      builder: (context, snapshot) {
        // 固定头部：卡皮巴拉机器人
        final botItem = _buildChatItem(
          "卡皮巴拉",
          "今天情绪也很稳定呢...",
          "12:00",
          "🐹",
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ChatBotPage(
                  name: "卡皮巴拉",
                  avatar: "🐹",
                  isBotMode: true,
                ),
              ),
            );
          },
        );

        List<Widget> children = [botItem, const SizedBox(height: 20)];

        if (snapshot.hasData && snapshot.data != null) {
          final conversations = snapshot.data!
              .map((e) => Conversation.fromJson(e))
              .toList();

          for (var conv in conversations) {
            children.add(
              _buildChatItem(
                conv.name,
                conv.lastMessage ?? "暂无消息",
                _formatTime(conv.updatedAt),
                conv.avatarUrl ?? "👤",
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatBotPage(
                        name: conv.name,
                        avatar: conv.avatarUrl ?? "👤",
                        conversationId: conv.id,
                        isBotMode: false,
                      ),
                    ),
                  );
                },
              ),
            );
            children.add(const SizedBox(height: 20));
          }
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: children,
        );
      },
    );
  }

  // 2. 群聊列表
  Widget _buildGroupList() {
    final stream = supabase
        .from('conversations')
        .stream(primaryKey: ['id'])
        .eq('type', 'group')
        .order('updated_at', ascending: false);

    return StreamBuilder<List<Map<String, dynamic>>>(
      key: const ValueKey("GroupList"),
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }

        final conversations = snapshot.data!
            .map((e) => Conversation.fromJson(e))
            .toList();

        if (conversations.isEmpty) {
          return _buildEmptyState("暂无群聊", "点击右上角 + 号加入群聊吧！");
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: conversations.length,
          separatorBuilder: (_, _) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final conv = conversations[index];
            return _buildChatItem(
              conv.name,
              conv.lastMessage ?? "...",
              _formatTime(conv.updatedAt),
              conv.avatarUrl ?? "🔥",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatBotPage(
                      name: conv.name,
                      avatar: conv.avatarUrl ?? "🔥",
                      conversationId: conv.id,
                      isBotMode: false,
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

  // 3. (新增) 好友申请列表
  Widget _buildRequestList() {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return const SizedBox();

    // 监听好友请求表
    // 注意：这里使用了 select 子句来关联查询 sender (profiles) 表的数据
    // 前提：Supabase 中 friend_requests.sender_id 需要设置外键指向 profiles.id
    final stream = supabase
        .from('friend_requests')
        .stream(primaryKey: ['id'])
        .eq('receiver_id', myId)
        .order('created_at', ascending: false)
        .map((data) {
          // 修改点 2: 在这里用 Dart 代码过滤出 'pending' 状态的数据
          return data.where((item) => item['status'] == 'pending').toList();
        });

    return StreamBuilder<List<Map<String, dynamic>>>(
      key: const ValueKey("RequestList"),
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }

        // 注意：Supabase 的 realtime stream 默认不支持 deep join 数据。
        // 如果这里 sender 数据为空，通常建议在 StreamBuilder 收到 ID 后再用 FutureBuilder 查详情，
        // 或者直接改用 FutureBuilder 轮询。
        // 为了演示流畅性，这里假设我们能获取 sender_id，前端再根据 sender_id 简单展示（或通过后续逻辑获取详情）。
        // 实际上线建议：建立 Postgres View 或使用 Edge Functions。

        final requests = snapshot.data!;

        if (requests.isEmpty) {
          return _buildEmptyState("没有新请求", "暂时没有人加你好友哦~");
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: requests.length,
          separatorBuilder: (_, _) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final req = requests[index];
            final senderId = req['sender_id'];
            // 简单起见，这里先显示 ID 或“陌生人”，实际应 Fetch Profile
            // 为了代码简洁，这里直接构建 UI
            return FutureBuilder<Map<String, dynamic>>(
              future: supabase
                  .from('profiles')
                  .select()
                  .eq('id', senderId)
                  .single(),
              builder: (context, profileSnap) {
                final profile = profileSnap.data;
                final name = profile?['username'] ?? "未知用户";
                final avatar = profile?['avatar_url'] ?? "👤";

                return _buildRequestItem(
                  requestId: req['id'],
                  name: name,
                  msg: "请求添加你为好友",
                  avatar: avatar,
                  senderId: senderId,
                );
              },
            );
          },
        );
      },
    );
  }

  // --- 交互逻辑 ---

  // 显示添加菜单
  void _showAddMenu() {
    showDialog(context: context, builder: (context) => _AddDialog());
  }

  // 处理好友请求 (同意/拒绝)
  Future<void> _handleRequest(
    int requestId,
    String senderId,
    bool accept,
  ) async {
    final myId = supabase.auth.currentUser!.id;

    try {
      if (accept) {
        // 1. 更新请求状态
        await supabase
            .from('friend_requests')
            .update({'status': 'accepted'})
            .eq('id', requestId);

        // 2. 创建私聊会话 (检查是否已存在略)
        // 这里只是简单演示插入逻辑
        final convRes = await supabase
            .from('conversations')
            .insert({
              'type': 'private',
              'name': '私聊', // 私聊通常显示对方名字，这里暂存通用名
            })
            .select()
            .single();

        // 3. 添加双方进会话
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
        // 拒绝
        await supabase
            .from('friend_requests')
            .update({'status': 'rejected'})
            .eq('id', requestId);
      }
    } catch (e) {
      debugPrint("操作失败: $e");
    }
  }

  // --- 基础组件封装 ---

  // 1. 欢迎页风格化按钮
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

  // 2. 聊天项组件
  Widget _buildChatItem(
    String name,
    String msg,
    String time,
    String avatar,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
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
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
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
    );
  }

  // 3. 好友申请项组件 (新增)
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
          Container(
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
          ),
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
                const SizedBox(height: 4),
                Text(
                  msg,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          // 拒绝按钮
          IconButton(
            onPressed: () => _handleRequest(requestId, senderId, false),
            icon: const Icon(Icons.close, color: Colors.red),
          ),
          // 同意按钮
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

  // 4. Tab 项组件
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
              width: 30, // 略微加宽适配文字
              color: Colors.black,
            ),
          if (!isActive) const SizedBox(height: 8),
        ],
      ),
    );
  }

  // 空状态展示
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
          const SizedBox(height: 10),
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

// 弹出的搜索/添加对话框
class _AddDialog extends StatefulWidget {
  @override
  State<_AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends State<_AddDialog> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isGroup = false; // false: 找人, true: 找群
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
            // 类型切换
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
            // 输入框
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
            // 按钮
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
        // 加入群聊逻辑: 往 conversation_participants 插入记录
        // 需先校验 conversation 是否存在且是 group (略)
        await supabase.from('conversation_participants').insert({
          'conversation_id': input, // 假设输入的是 conversation UUID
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
        // 加好友逻辑: 插入 friend_requests
        await supabase.from('friend_requests').insert({
          'sender_id': myId,
          'receiver_id': input, // 假设输入的是用户 UUID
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
      debugPrint("操作失败: $e");
      setState(() => _statusMsg = "操作失败: 请检查ID是否正确");
    }
  }
}
