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

  /// 搜索用户 (手机号、用户名、ID 或 自定义 ID)
  static Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final res = await supabase
          .from('profiles')
          .select('id, username, avatar_url, phone, custom_id')
          .or(
            'username.ilike.%$query%,id.eq.$query,phone.eq.$query,custom_id.eq.$query',
          );

      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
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

  /// 关注用户 (互相关注后自动成为蜂友)
  static Future<bool> followUser(String targetUserId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null || userId == targetUserId) return false;
    try {
      // 1. 插入关注记录
      await supabase.from('follows').upsert({
        'follower_id': userId,
        'following_id': targetUserId,
      });

      // 2. 检查是否达成互关
      final isMutual = await _checkMutualFollow(userId, targetUserId);
      if (isMutual) {
        // 3. 达成互关，自动创建私聊会话
        try {
          await ChatService.getOrCreatePrivateChat(targetUserId);
        } catch (e) {
          debugPrint("Mutual follow chat creation failed: $e");
        }
      }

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

  /// 内部方法：检查互关
  static Future<bool> _checkMutualFollow(String userA, String userB) async {
    try {
      final res = await supabase
          .from('follows')
          .select('follower_id')
          .or(
            'and(follower_id.eq.$userA,following_id.eq.$userB),and(follower_id.eq.$userB,following_id.eq.$userA)',
          );

      return (res as List).length >= 2;
    } catch (e) {
      debugPrint('Check mutual follow failed: $e');
      return false;
    }
  }

  /// 获取互关用户 (蜂友) 列表
  static Future<List<Map<String, dynamic>>> fetchFriends() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    try {
      // 1. 找出我关注的人 IDs
      final followingResp = await supabase
          .from('follows')
          .select('following_id')
          .eq('follower_id', userId);

      final List followingList = followingResp as List;
      final followingIds = followingList
          .map((f) => f['following_id'] as String)
          .toList();
      if (followingIds.isEmpty) return [];

      // 2. 在这些人中，找出也关注了我的人 (互关)
      final mutualResp = await supabase
          .from('follows')
          .select('follower_id')
          .eq('following_id', userId)
          .inFilter('follower_id', followingIds);

      final List mutualList = mutualResp as List;
      final mutualIds = mutualList
          .map((m) => m['follower_id'] as String)
          .toList();
      if (mutualIds.isEmpty) return [];

      // 3. 获取这些人的个人资料
      final profilesResp = await supabase
          .from('profiles')
          .select('id, username, avatar_url')
          .inFilter('id', mutualIds);

      return List<Map<String, dynamic>>.from(profilesResp as List);
    } catch (e) {
      debugPrint('Fetch friends failed: $e');
      return [];
    }
  }

  /// 获取互关用户 ID 列表
  static Future<List<String>> fetchMutualFollowIds() async {
    final friends = await fetchFriends();
    return friends.map((f) => f['id'] as String).toList();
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
}
