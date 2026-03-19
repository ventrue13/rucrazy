import 'package:flutter/material.dart';
import '../../services/chat.dart';
import '../../widgets/crazy_ui.dart';
import 'conversation.dart';

class GroupSquarePage extends StatefulWidget {
  const GroupSquarePage({super.key});

  @override
  State<GroupSquarePage> createState() => _GroupSquarePageState();
}

class _GroupSquarePageState extends State<GroupSquarePage> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "群聊广场",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: CrazyTextField(
              hintText: "搜索你感兴趣的发疯群",
              prefixIcon: const Icon(Icons.search),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: ChatService.getPublicGroupsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                var groups = snapshot.data ?? [];
                if (_searchQuery.isNotEmpty) {
                  groups = groups.where((g) {
                    final name = (g['name'] ?? "").toString().toLowerCase();
                    return name.contains(_searchQuery.toLowerCase());
                  }).toList();
                }

                if (groups.isEmpty) {
                  return const Center(
                    child: Text(
                      "没有找到相关的群聊",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: groups.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final String name = group['name'] ?? "未命名群聊";
                    final String desc = group['description'] ?? "这个群主很懒，什么也没留下";
                    final String avatar = group['avatar_url'] ?? "🔥";

                    return FutureBuilder<int>(
                      future: ChatService.getMemberCount(group['id']),
                      builder: (context, countSnap) {
                        final memberCount = countSnap.data ?? 0;

                        return CrazyCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CrazyAvatar(
                                avatarUrl: avatar,
                                fallbackText: avatar,
                                size: 50,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      desc,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "$memberCount 人",
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  CrazyButton(
                                    onTap: () => _handleJoinGroup(group),
                                    color: Colors.black,
                                    padding: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      child: const Text(
                                        "加入",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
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
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleJoinGroup(Map<String, dynamic> group) async {
    final chatId = group['id'] as String;
    final res = await ChatService.joinGroup(chatId);

    if (!mounted) return;

    if (res['success'] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConversationPage(
            chatId: chatId,
            name: group['name'] ?? "群聊",
            avatar: group['avatar_url'] ?? "🔥",
          ),
        ),
      );
    } else if (res['requires_verification'] == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(res['message'] ?? "需要群主验证")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("加入失败: ${res['error'] ?? '未知错误'}")),
      );
    }
  }
}
