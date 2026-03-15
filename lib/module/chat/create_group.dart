import 'package:flutter/material.dart';
import '../../services/social.dart';
import '../../services/chat.dart';
import '../../widgets/crazy_ui.dart';

class CreateGroupPage extends StatefulWidget {
  const CreateGroupPage({super.key});

  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  List<Map<String, dynamic>> _friends = [];
  final Set<String> _selectedIds = {};
  bool _loading = true;
  final TextEditingController _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    setState(() => _loading = true);
    final res = await SocialService.fetchFriends();
    if (mounted) {
      setState(() {
        _friends = res;
        _loading = false;
      });
    }
  }

  Future<void> _createGroup() async {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("请选择至少一个好友")));
      return;
    }

    final title = _titleController.text.trim().isEmpty
        ? null
        : _titleController.text.trim();
    final convId = await ChatService.createGroupConversation(
      participantIds: _selectedIds.toList(),
      title: title,
    );

    if (convId != null && mounted) {
      Navigator.pop(context); // Close create group page
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("群聊已创建")));
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("创建失败，请稍后重试")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "发起群聊",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          TextButton(
            onPressed: _selectedIds.isNotEmpty ? _createGroup : null,
            child: Text(
              "确定(${_selectedIds.length})",
              style: TextStyle(
                color: _selectedIds.isNotEmpty ? Colors.amber : Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: "给群聊起个名字 (可选)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: _friends.isEmpty
                      ? const Center(
                          child: Text(
                            "暂无好友",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _friends.length,
                          itemBuilder: (context, index) {
                            final friend = _friends[index];
                            final id = friend['id'] as String;
                            final isSelected = _selectedIds.contains(id);

                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedIds.add(id);
                                  } else {
                                    _selectedIds.remove(id);
                                  }
                                });
                              },
                              title: Row(
                                children: [
                                  CrazyAvatar(
                                    avatarUrl: friend['avatar_url'],
                                    fallbackText: friend['username']?[0],
                                    size: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    friend['username'] ?? "未知用户",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              activeColor: Colors.amber,
                              checkColor: Colors.black,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
