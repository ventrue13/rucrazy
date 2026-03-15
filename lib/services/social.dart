import 'package:flutter/material.dart';
import 'auth.dart';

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
          .select('id, profiles(id, nickname, avatar_url), status')
          .eq('receiver_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      debugPrint("获取好友请求失败: $e");
      return [];
    }
  }

  /// 实时获取关注列表流
  static Stream<List<Map<String, dynamic>>> followersStream() {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return const Stream.empty();

    return supabase
        .from('friend_requests') // 此处仅为示例，需根据实际关注逻辑调整表名
        .stream(primaryKey: ['id'])
        .eq('receiver_id', userId);
  }
}
