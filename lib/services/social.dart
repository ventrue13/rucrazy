import 'package:flutter/material.dart';
import 'auth.dart';
import 'chat.dart';

class SocialService {
  /// Submit a report for a post or comment.
  static Future<bool> reportContent({
    required String reporterId,
    required String targetType,
    required String targetId,
    required String reason,
    String? details,
  }) async {
    try {
      await supabase.from('post_reports').insert({
        'reporter_id': reporterId,
        'target_type': targetType,
        'target_id': targetId,
        'reason': reason,
        'details': details?.trim(),
        'status': 'open',
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('Report failed: $e');
      return false;
    }
  }

  /// Send a friend request to [receiverId].
  static Future<String> sendFriendRequest({
    required String senderId,
    required String receiverId,
  }) async {
    if (senderId == receiverId) return "不能添加自己为好友";

    try {
      final existing = await supabase.from('friend_requests').select().match({
        'sender_id': senderId,
        'receiver_id': receiverId,
      }).maybeSingle();

      if (existing != null && existing['status'] == 'pending') {
        return "请求已发送，等待对方处理";
      }

      await supabase.from('friend_requests').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });
      return "好友请求已发送";
    } catch (e) {
      debugPrint("Send friend request failed: $e");
      return "发送失败，请稍后重试";
    }
  }

  /// Check if a friend request is already sent.
  static Future<bool> hasSentRequest(String senderId, String receiverId) async {
    try {
      final res = await supabase.from('friend_requests').select('id').match({
        'sender_id': senderId,
        'receiver_id': receiverId,
      }).maybeSingle();
      return res != null;
    } catch (_) {
      return false;
    }
  }

  /// 获取用户好友请求记录
  static Future<List<Map<String, dynamic>>> fetchFriendRequests() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final res = await supabase
          .from('friend_requests')
          .select('id, profiles:sender_id(id, username, avatar_url), status')
          .eq('receiver_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      debugPrint("获取好友请求失败: $e");
      return [];
    }
  }

  /// 处理好友请求 (接受/拒绝)
  static Future<bool> handleFriendRequest({
    required int requestId,
    required bool accept,
  }) async {
    try {
      if (accept) {
        // 先获取请求详情以拿到 sender_id 和 receiver_id
        final req = await supabase
            .from('friend_requests')
            .select('sender_id, receiver_id')
            .eq('id', requestId)
            .single();

        final senderId = req['sender_id'];

        // 调用 ChatService 创建私聊
        try {
          await ChatService.getOrCreatePrivateChat(senderId);
        } catch (e) {
          debugPrint("Auto create chat failed: $e");
        }

        await supabase
            .from('friend_requests')
            .update({'status': 'accepted'})
            .eq('id', requestId);
      } else {
        await supabase
            .from('friend_requests')
            .update({'status': 'rejected'})
            .eq('id', requestId);
      }

      return true;
    } catch (e) {
      debugPrint("处理好友请求失败: $e");
      return false;
    }
  }

  /// 获取好友列表 (互相关注/已接受请求)
  static Future<List<Map<String, dynamic>>> fetchFriends() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      // 在 friend_requests 表中查找 status 为 accepted 的记录
      // 可能是当前用户作为发送者，也可能是作为接收者
      final sentRequests = await supabase
          .from('friend_requests')
          .select('receiver_id, profiles:receiver_id(id, username, avatar_url)')
          .eq('sender_id', userId)
          .eq('status', 'accepted');

      final receivedRequests = await supabase
          .from('friend_requests')
          .select('sender_id, profiles:sender_id(id, username, avatar_url)')
          .eq('receiver_id', userId)
          .eq('status', 'accepted');

      final List<Map<String, dynamic>> friends = [];

      for (var r in sentRequests) {
        if (r['profiles'] != null) {
          friends.add(Map<String, dynamic>.from(r['profiles']));
        }
      }
      for (var r in receivedRequests) {
        if (r['profiles'] != null) {
          friends.add(Map<String, dynamic>.from(r['profiles']));
        }
      }

      return friends;
    } catch (e) {
      debugPrint("获取好友列表失败: $e");
      return [];
    }
  }

  /// 搜索用户 (手机号、用户名、ID 或 自定义 ID)
  static Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      // 尝试通过 ID (UUID 格式)、username、phone 或 custom_id 搜索
      final res = await supabase
          .from('profiles')
          .select('id, username, avatar_url, phone, custom_id')
          .or(
            'username.ilike.%$query%,id.eq.$query,phone.eq.$query,custom_id.eq.$query',
          );

      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      // 如果 UUID 格式不对 eq 会报错，这里回退到模糊搜索 username/phone/custom_id
      try {
        final res = await supabase
            .from('profiles')
            .select('id, username, avatar_url, phone, custom_id')
            .or('username.ilike.%$query%,phone.eq.$query,custom_id.eq.$query');
        return List<Map<String, dynamic>>.from(res);
      } catch (e2) {
        debugPrint("搜索用户失败: $e2");
        return [];
      }
    }
  }

  /// 获取未读/待处理的好友请求数量流
  static Stream<int> pendingRequestsCountStream() {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return Stream.value(0);

    // Filter for 'pending' status ONLY to ensure red dot disappears after handling
    return supabase
        .from('friend_requests')
        .stream(primaryKey: ['id'])
        .map(
          (list) => list
              .where(
                (r) =>
                    r['receiver_id'] == userId &&
                    (r['status'] == 'pending' || r['status'] == null),
              )
              .length,
        );
  }

  /// 实时获取关注列表流
  static Stream<List<Map<String, dynamic>>> followersStream() {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return const Stream.empty();

    return supabase
        .from('follows')
        .stream(primaryKey: ['follower_id', 'following_id'])
        .eq('follower_id', userId);
  }

  /// 关注用户
  static Future<bool> followUser(String targetUserId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;
    try {
      await supabase.from('follows').insert({
        'follower_id': userId,
        'following_id': targetUserId,
      });
      return true;
    } catch (e) {
      debugPrint('Follow failed: $e');
      return false;
    }
  }

  /// 取消关注
  static Future<bool> unfollowUser(String targetUserId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;
    try {
      await supabase.from('follows').delete().match({
        'follower_id': userId,
        'following_id': targetUserId,
      });
      return true;
    } catch (e) {
      debugPrint('Unfollow failed: $e');
      return false;
    }
  }

  /// 检查是否关注
  static Future<bool> isFollowing(String targetUserId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;
    try {
      final res = await supabase.from('follows').select('follower_id').match({
        'follower_id': userId,
        'following_id': targetUserId,
      }).maybeSingle();
      return res != null;
    } catch (_) {
      return false;
    }
  }

  /// 获取互关用户 (蜂友)
  static Future<List<String>> fetchMutualFollowIds() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    try {
      // 这里的逻辑：找出我关注的人，且他们也关注了我
      final following = await supabase
          .from('follows')
          .select('following_id')
          .eq('follower_id', userId);

      final followingIds = (following as List)
          .map((f) => f['following_id'] as String)
          .toList();
      if (followingIds.isEmpty) return [];

      final mutual = await supabase
          .from('follows')
          .select('follower_id')
          .eq('following_id', userId)
          .inFilter('follower_id', followingIds);

      return (mutual as List).map((m) => m['follower_id'] as String).toList();
    } catch (e) {
      debugPrint('Fetch mutual follows failed: $e');
      return [];
    }
  }
}
