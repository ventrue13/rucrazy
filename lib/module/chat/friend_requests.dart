import 'package:flutter/material.dart';
import '../../services/social.dart';
import '../../widgets/crazy_ui.dart';

class FriendRequestsPage extends StatefulWidget {
  const FriendRequestsPage({super.key});

  @override
  State<FriendRequestsPage> createState() => _FriendRequestsPageState();
}

class _FriendRequestsPageState extends State<FriendRequestsPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _requests = [];

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _loading = true);
    final res = await SocialService.fetchFriendRequests();
    if (mounted) {
      setState(() {
        _requests = res;
        _loading = false;
      });
    }
  }

  Future<void> _handleRequest(String id, bool accept) async {
    final success = await SocialService.handleFriendRequest(
      requestId: id,
      accept: accept,
    );
    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(accept ? "已接受好友请求" : "已拒绝好友请求")));
      _loadRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "好友申请",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : _requests.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _requests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final req = _requests[index];
                final profile = req['profiles'] as Map<String, dynamic>?;
                final status = req['status'] as String;

                return CrazyCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CrazyAvatar(
                        avatarUrl: profile?['avatar_url'] ?? '',
                        fallbackText: profile?['username']?[0] ?? '?',
                        size: 48,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile?['username'] ?? "未知用户",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            if (status != 'pending')
                              Text(
                                status == 'accepted' ? "已接受" : "已拒绝",
                                style: TextStyle(
                                  color: status == 'accepted'
                                      ? Colors.green
                                      : Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (status == 'pending') ...[
                        TextButton(
                          onPressed: () => _handleRequest(req['id'], false),
                          child: const Text(
                            "拒绝",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _handleRequest(req['id'], true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text("接受"),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_outline, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text("暂无好友申请", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
