import 'package:flutter/material.dart';
import '../widgets/crazy_ui.dart';
import '../services/auth.dart';
import '../services/social.dart';
import '../page/profile.dart';

class UserProfileCard extends StatefulWidget {
  final String userId;
  const UserProfileCard({super.key, required this.userId});

  static void show(BuildContext context, String userId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProfilePage(userId: userId, onBack: () => Navigator.pop(context)),
      ),
    );
  }

  @override
  State<UserProfileCard> createState() => _UserProfileCardState();
}

class _UserProfileCardState extends State<UserProfileCard> {
  late Future<Map<String, dynamic>?> _profileFuture;
  bool _isFollowing = false;
  bool _requestSent = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchProfile();
    _checkStatus();
  }

  Future<Map<String, dynamic>?> _fetchProfile() async {
    return await AuthService.getProfile(widget.userId);
  }

  Future<void> _checkStatus() async {
    final following = await SocialService.isFollowing(widget.userId);
    final currentUserId = AuthService.currentUser?.id;
    bool requestSent = false;
    if (currentUserId != null) {
      requestSent = await SocialService.hasSentRequest(
        currentUserId,
        widget.userId,
      );
    }
    if (mounted) {
      setState(() {
        _isFollowing = following;
        _requestSent = requestSent;
      });
    }
  }

  Future<void> _handleFollow() async {
    final success = _isFollowing
        ? await SocialService.unfollowUser(widget.userId)
        : await SocialService.followUser(widget.userId);
    if (success && mounted) {
      setState(() => _isFollowing = !_isFollowing);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_isFollowing ? "关注成功" : "已取消关注")));
    }
  }

  Future<void> _handleAddFriend() async {
    final currentUserId = AuthService.currentUser?.id;
    if (currentUserId == null) return;

    final msg = await SocialService.sendFriendRequest(
      senderId: currentUserId,
      receiverId: widget.userId,
    );

    if (mounted) {
      setState(() => _requestSent = true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
      child: FutureBuilder<Map<String, dynamic>?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 300,
              child: Center(
                child: CircularProgressIndicator(color: Colors.amber),
              ),
            );
          }
          final profile = snapshot.data;
          if (profile == null) {
            return const SizedBox(
              height: 200,
              child: Center(child: Text("找不到该疯友")),
            );
          }

          final username = profile['username'] ?? "神秘疯友";
          final customId =
              profile['custom_id'] ?? profile['id'].toString().substring(0, 8);
          final bio = profile['bio'] ?? "这家伙很懒，什么也没留下";
          final avatarUrl = profile['avatar_url'];
          final statusText = profile['status_text'];

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 顶部条
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // 个人信息头部
              Row(
                children: [
                  CrazyAvatar(
                    avatarUrl: avatarUrl,
                    fallbackText: username,
                    size: 80,
                    borderRadius: 40,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          username,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "ID: $customId",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        if (statusText != null && statusText.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.mood,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statusText,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.amber,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 简介
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  bio,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // 按钮组
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _handleFollow,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: _isFollowing
                              ? Colors.grey[300]!
                              : Colors.amber,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        foregroundColor: _isFollowing
                            ? Colors.grey
                            : Colors.amber,
                      ),
                      child: Text(
                        _isFollowing ? "已关注" : "关注",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _requestSent ? null : _handleAddFriend,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        disabledBackgroundColor: Colors.grey[200],
                      ),
                      child: Text(
                        _requestSent ? "申请已发送" : "加为好友",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
