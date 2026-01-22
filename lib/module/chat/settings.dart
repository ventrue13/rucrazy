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
      _showSnack("Failed to update settings");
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
        title: const Text("修改备注"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "请输入新备注"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text("确定"),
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
        _showSnack("Failed to update alias");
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
          Navigator.pop(context); // Go back to list (optional)
        }
      } catch (e) {
        _showSnack("Operation failed");
      }
    }
  }

  /// Delete Conversation / Unfriend
  Future<void> _deleteRelationship() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    final confirm = await _showConfirmDialog(
      title: "解除疯友关系",
      content: "确定要删除该联系人并清除聊天记录吗？",
      isDangerous: true,
    );

    if (confirm == true) {
      try {
        // Option 1: Just remove myself from the conversation (Group style)
        // Option 2: Delete the relationship logic (App specific)
        // Here we remove the participant row
        await supabase.from('conversation_participants').delete().match({
          'conversation_id': widget.conversationId,
          'user_id': myId,
        });

        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } catch (e) {
        _showSnack("Delete failed");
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
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              title,
              style: TextStyle(color: isDangerous ? Colors.red : null),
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
    // UI matches the provided design image
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.black,
              size: 16,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "聊天设置",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: 20),
                  _buildActionTile(
                    label: "修改备注",
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _alias ?? widget.targetName,
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                    onTap: _updateAlias,
                    icon: Icons.edit_outlined,
                  ),
                  const SizedBox(height: 15),
                  _buildActionTile(
                    label: "消息免打扰",
                    trailing: Switch(
                      value: _isMuted,
                      activeThumbColor: Colors.white,
                      activeTrackColor: Colors.black,
                      onChanged: _toggleMute,
                    ),
                    onTap: () => _toggleMute(!_isMuted),
                    icon: Icons.notifications_off_outlined,
                  ),
                  const SizedBox(height: 40),
                  _buildButton(
                    text: "加入黑名单",
                    icon: Icons.shield_outlined,
                    color: Colors.red,
                    isOutline: true,
                    onTap: _blockUser,
                  ),
                  const SizedBox(height: 15),
                  _buildButton(
                    text: "解除疯友关系",
                    icon: Icons.person_remove_outlined,
                    color: Colors.red,
                    isOutline: true,
                    onTap: _deleteRelationship,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(width: 2, color: Colors.black),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: widget.targetAvatar.startsWith('http')
                  ? Image.network(
                      widget.targetAvatar,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                      alignment: Alignment.center,
                      child: Text(
                        widget.targetAvatar,
                        style: const TextStyle(fontSize: 40),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.targetName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            "CrazyID: ${widget.targetUserId.substring(0, 8)}...", // Simplified ID display
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required String label,
    required Widget trailing,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(width: 2, color: Colors.black),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required IconData icon,
    required Color color,
    required bool isOutline,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(width: 2, color: color),
          boxShadow: [
            BoxShadow(
              offset: const Offset(4, 4),
              color: color.withValues(alpha: 0.2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
