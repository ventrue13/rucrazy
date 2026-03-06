import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatSettingsPage extends StatefulWidget {
  final String conversationId;
  final String targetUserId; // The ID of the person we are chatting with
  final String targetName;
  final String targetAvatar;

  const ChatSettingsPage({
    super.key,
    required this.conversationId,
    required this.targetUserId,
    required this.targetName,
    required this.targetAvatar,
  });

  @override
  State<ChatSettingsPage> createState() => _ChatSettingsPageState();
}

class _ChatSettingsPageState extends State<ChatSettingsPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool _isMuted = false;
  String? _alias;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Load current user settings for this conversation
  Future<void> _loadSettings() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    try {
      final data = await supabase
          .from('conversation_participants')
          .select('is_muted, alias')
          .eq('conversation_id', widget.conversationId)
          .eq('user_id', myId)
          .single();

      if (mounted) {
        setState(() {
          _isMuted = data['is_muted'] ?? false;
          _alias = data['alias'];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading settings: $e");
    }
  }

  /// Update Mute Status
  Future<void> _toggleMute(bool value) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    setState(() => _isMuted = value);

    try {
      await supabase
          .from('conversation_participants')
          .update({'is_muted': value})
          .match({'conversation_id': widget.conversationId, 'user_id': myId});
    } catch (e) {
      // Revert on error
      setState(() => _isMuted = !value);
      _showSnack("更新设置失败");
    }
  }

  /// Update Alias
  Future<void> _updateAlias() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    final controller = TextEditingController(text: _alias ?? widget.targetName);

    // Show Dialog
    final newAlias = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "修改备注",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "请输入新备注",
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFEEEEEE)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("取消", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text("确定", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );

    if (newAlias != null) {
      try {
        await supabase
            .from('conversation_participants')
            .update({'alias': newAlias})
            .match({'conversation_id': widget.conversationId, 'user_id': myId});

        setState(() {
          _alias = newAlias;
        });
      } catch (e) {
        _showSnack("修改备注失败");
      }
    }
  }

  /// Block User
  Future<void> _blockUser() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    final confirm = await _showConfirmDialog(
      title: "加入黑名单",
      content: "加入黑名单后，你们将无法互发消息。确定吗？",
      isDangerous: true,
    );

    if (confirm == true) {
      try {
        await supabase.from('user_blocks').insert({
          'blocker_id': myId,
          'blocked_id': widget.targetUserId,
        });
        if (mounted) {
          _showSnack("已加入黑名单");
          Navigator.pop(context); // Go back to chat
          Navigator.pop(context); // Go back to list
        }
      } catch (e) {
        _showSnack("操作失败");
      }
    }
  }

  /// Delete Conversation / Unfriend
  Future<void> _deleteRelationship() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    final confirm = await _showConfirmDialog(
      title: "解除朋友关系",
      content: "确定要删除该联系人并清除聊天记录吗？",
      isDangerous: true,
    );

    if (confirm == true) {
      try {
        await supabase.from('conversation_participants').delete().match({
          'conversation_id': widget.conversationId,
          'user_id': myId,
        });

        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } catch (e) {
        _showSnack("删除失败");
      }
    }
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String content,
    bool isDangerous = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Text(content, style: const TextStyle(color: Colors.black87)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("取消", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              "确定",
              style: TextStyle(color: isDangerous ? Colors.red : Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // 浅灰背景，突出白色卡片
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
        title: const Text(
          "聊天设置",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                _buildProfileCard(),
                const SizedBox(height: 20),

                // 功能区
                Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      _buildActionTile(
                        label: "查看用户资料",
                        trailingText: widget.targetName,
                        onTap: () async {
                          // TODO: open a profile viewer if you have one
                        },
                      ),
                      const Divider(
                        height: 1,
                        indent: 16,
                        color: Color(0xFFF0F0F0),
                      ),
                      _buildActionTile(
                        label: "设置备注和标签",
                        trailingText: _alias ?? widget.targetName,
                        onTap: _updateAlias,
                      ),
                      const Divider(
                        height: 1,
                        indent: 16,
                        color: Color(0xFFF0F0F0),
                      ),
                      _buildActionTile(
                        label: "消息免打扰",
                        trailingWidget: Switch(
                          value: _isMuted,
                          activeTrackColor: Colors.green.withValues(alpha: 0.5),
                          activeThumbColor: Colors.green,
                          onChanged: _toggleMute,
                        ),
                        onTap: () => _toggleMute(!_isMuted),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 危险操作区
                Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      _buildActionTile(
                        label: "加入黑名单",
                        labelColor: Colors.red,
                        onTap: _blockUser,
                        showArrow: false,
                      ),
                      const Divider(
                        height: 1,
                        indent: 16,
                        color: Color(0xFFF0F0F0),
                      ),
                      _buildActionTile(
                        label: "删除联系人",
                        labelColor: Colors.red,
                        onTap: _deleteRelationship,
                        showArrow: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: const Color(0xFFF0F0F0),
            backgroundImage: widget.targetAvatar.startsWith('http')
                ? NetworkImage(widget.targetAvatar)
                : null,
            child: !widget.targetAvatar.startsWith('http')
                ? Text(
                    widget.targetAvatar,
                    style: const TextStyle(fontSize: 35),
                  )
                : null,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _alias ?? widget.targetName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_alias != null && _alias != widget.targetName)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      "昵称: ${widget.targetName}",
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  "UUID: ${widget.targetUserId.substring(0, 8)}...",
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required String label,
    Color labelColor = Colors.black87,
    String? trailingText,
    Widget? trailingWidget,
    bool showArrow = true,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 16, color: labelColor),
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText,
                style: const TextStyle(color: Colors.grey, fontSize: 15),
              ),
            if (trailingWidget != null) trailingWidget,
            if (showArrow && trailingWidget == null) ...[
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ],
          ],
        ),
      ),
    );
  }
}
