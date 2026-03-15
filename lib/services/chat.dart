import 'package:flutter/material.dart';
import 'auth.dart';

class ChatService {
  /// Get total member count for a conversation.
  static Future<int> getMemberCount(String conversationId) async {
    try {
      final res = await supabase
          .from('conversation_participants')
          .select()
          .eq('conversation_id', conversationId);
      final list = res as List;
      return list.length;
    } catch (e) {
      debugPrint('Get member count failed: $e');
      return 0;
    }
  }

  /// Check if a group needs verification (member count > 100).
  static Future<bool> needsVerification(String conversationId) async {
    try {
      final conv = await supabase
          .from('conversations')
          .select('requires_verification')
          .eq('id', conversationId)
          .maybeSingle();
      if (conv?['requires_verification'] == true) return true;

      final count = await getMemberCount(conversationId);
      return count >= 100;
    } catch (e) {
      debugPrint('Check verification failed: $e');
      return false;
    }
  }

  /// Create or get a private conversation between the current user and [targetUserId].
  static Future<String?> getOrCreatePrivateConversation(
    String targetUserId,
  ) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return null;

    try {
      try {
        final rpcRes = await supabase.rpc(
          'get_or_create_conversation',
          params: {'target_user_id': targetUserId},
        );

        if (rpcRes != null) {
          if (rpcRes is List && rpcRes.isNotEmpty) {
            final first = rpcRes.first;
            if (first is Map && first['id'] != null) {
              return first['id'] as String;
            }
          } else if (rpcRes is Map && rpcRes['id'] != null) {
            return rpcRes['id'] as String;
          } else if (rpcRes is String) {
            return rpcRes;
          }
        }
      } catch (rpcErr) {
        debugPrint(
          'RPC get_or_create_conversation failed, falling back: $rpcErr',
        );
      }

      final myConvs = await supabase
          .from('conversation_participants')
          .select('conversation_id')
          .eq('user_id', myId);

      final List myConvRows = List<dynamic>.from(myConvs);
      final convIds = myConvRows
          .map((r) => r['conversation_id'] as String)
          .toList();

      if (convIds.isNotEmpty) {
        final idsQuoted = convIds.map((e) => '"$e"').join(',');
        final common = await supabase
            .from('conversation_participants')
            .select('conversation_id')
            .filter('conversation_id', 'in', '($idsQuoted)')
            .eq('user_id', targetUserId);

        final List commonRows = List<dynamic>.from(common);
        if (commonRows.isNotEmpty) {
          return commonRows.first['conversation_id'] as String;
        }
      }

      final newConv = await supabase
          .from('conversations')
          .insert({'type': 'private'})
          .select('id');
      final List newConvRows = List<dynamic>.from(newConv);
      if (newConvRows.isEmpty) return null;
      final convId = newConvRows.first['id'] as String;

      await supabase.from('conversation_participants').insert([
        {'conversation_id': convId, 'user_id': myId},
        {'conversation_id': convId, 'user_id': targetUserId},
      ]);

      return convId;
    } catch (e) {
      debugPrint('getOrCreatePrivateConversation failed: $e');
      return null;
    }
  }

  /// 创建群组会话
  static Future<String?> createGroupConversation({
    required List<String> participantIds,
    String? title,
  }) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return null;

    try {
      // 1. 创建群组会话记录
      final newConv = await supabase
          .from('conversations')
          .insert({'type': 'group', 'title': title})
          .select('id')
          .single();

      final convId = newConv['id'] as String;

      // 2. 添加所有参与者 (包含自己)
      final allParticipants = {myId, ...participantIds};
      final List<Map<String, dynamic>> participantsData = allParticipants
          .map(
            (id) => {
              'conversation_id': convId,
              'user_id': id,
              'role': id == myId ? 'admin' : 'member',
            },
          )
          .toList();

      await supabase.from('conversation_participants').insert(participantsData);

      return convId;
    } catch (e) {
      debugPrint('createGroupConversation failed: $e');
      return null;
    }
  }

  static Future<Map<String, Map<String, dynamic>>>
  fetchProfilesForConversations(
    List<Map<String, dynamic>> convs,
    List<Map<String, dynamic>> participants,
    String myId,
  ) async {
    try {
      final convIds = convs.map((c) => c['id'] as String).toList();
      if (convIds.isEmpty) return {};

      final idsQuoted = convIds.map((e) => '"$e"').join(',');
      final cpResp = await supabase
          .from('conversation_participants')
          .select('conversation_id,user_id')
          .filter('conversation_id', 'in', '($idsQuoted)')
          .neq('user_id', myId);

      final List cpRows = List<Map<String, dynamic>>.from(
        cpResp as List<dynamic>,
      );
      final Map<String, String> convToOtherUser = {};
      final Set<String> userIds = {};

      for (final row in cpRows) {
        final convId = row['conversation_id'] as String;
        final userId = row['user_id'] as String;
        convToOtherUser[convId] = userId;
        userIds.add(userId);
      }

      if (userIds.isEmpty) return {};

      final uidList = userIds.map((e) => '"$e"').join(',');
      final profResp = await supabase
          .from('profiles')
          .select('id,username,avatar_url,gender,birthday')
          .filter('id', 'in', '($uidList)');

      final List profRows = List<Map<String, dynamic>>.from(
        profResp as List<dynamic>,
      );
      final Map<String, Map<String, dynamic>> idToProfile = {};
      for (final p in profRows) {
        idToProfile[p['id'] as String] = Map<String, dynamic>.from(p as Map);
      }

      final Map<String, Map<String, dynamic>> convProfileMap = {};
      convToOtherUser.forEach((convId, userId) {
        if (idToProfile.containsKey(userId)) {
          convProfileMap[convId] = idToProfile[userId]!;
        }
      });

      return convProfileMap;
    } catch (e) {
      debugPrint('Failed to fetch profiles for convs: $e');
      return {};
    }
  }

  static Stream<List<Map<String, dynamic>>> getParticipantsStream(
    String userId,
  ) {
    return supabase
        .from('conversation_participants')
        .stream(primaryKey: ['conversation_id', 'user_id'])
        .eq('user_id', userId);
  }

  static Stream<List<Map<String, dynamic>>> getConversationsStream({
    required List<String> conversationIds,
    required String type,
  }) {
    return supabase
        .from('conversations')
        .stream(primaryKey: ['id'])
        .order('updated_at', ascending: false)
        .map(
          (data) => data
              .where(
                (c) =>
                    conversationIds.contains(c['id']) &&
                    (c['type'] ?? 'private') == type,
              )
              .toList(),
        );
  }

  /// Start searching for a match.
  static Future<bool> startMatching(String userId, String? tag) async {
    try {
      await supabase.from('buddy_matching').insert({
        'user_id': userId,
        'interest_tag': tag,
        'status': 'searching',
      });
      return true;
    } catch (e) {
      debugPrint('Start matching failed: $e');
      return false;
    }
  }

  /// Cancel matching.
  static Future<bool> cancelMatching(String userId) async {
    try {
      await supabase.from('buddy_matching').delete().match({
        'user_id': userId,
        'status': 'searching',
      });
      return true;
    } catch (e) {
      debugPrint('Cancel matching failed: $e');
      return false;
    }
  }

  /// Stream matching status for current user.
  static Stream<List<Map<String, dynamic>>> getMatchingStream(String userId) {
    return supabase
        .from('buddy_matching')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1);
  }

  /// Join a group, checking for verification if needed.
  static Future<Map<String, dynamic>> joinGroup(String conversationId) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return {'success': false, 'error': '未登录'};

    try {
      final needsV = await needsVerification(conversationId);
      if (needsV) {
        // Create a verification request (placeholder for now: just return info)
        return {
          'success': false,
          'requires_verification': true,
          'message': '该群聊人数较多，需要群主验证',
        };
      }

      await supabase.from('conversation_participants').insert({
        'conversation_id': conversationId,
        'user_id': myId,
        'role': 'member',
      });

      return {'success': true};
    } catch (e) {
      debugPrint('Join group failed: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<bool> acceptMatch(String matchId, String peerId) async {
    try {
      final myId = supabase.auth.currentUser?.id;
      if (myId == null) return false;

      // Update match status
      await supabase
          .from('buddy_matching')
          .update({'status': 'matched', 'matched_with': peerId})
          .eq('id', matchId);

      // Create conversation
      await getOrCreatePrivateConversation(peerId);
      return true;
    } catch (e) {
      debugPrint('Accept match failed: $e');
      return false;
    }
  }
}
