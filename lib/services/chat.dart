import 'package:flutter/material.dart';
import 'auth.dart';

class ChatService {
  /// Simple in-memory cache for profiles to avoid O(N) database spam on every message.
  static final Map<String, Map<String, dynamic>> _profileCache = {};

  /// Get total member count for a chat.
  static Future<int> getMemberCount(String chatId) async {
    try {
      final res = await supabase
          .from('chat_participants')
          .select()
          .eq('chat_id', chatId);
      final list = res as List;
      return list.length;
    } catch (e) {
      debugPrint('Get member count failed: $e');
      return 0;
    }
  }

  /// Check if a group needs verification (member count > 100).
  static Future<bool> needsVerification(String chatId) async {
    try {
      final conv = await supabase
          .from('chats')
          .select('requires_verification')
          .eq('id', chatId)
          .maybeSingle();
      if (conv?['requires_verification'] == true) return true;

      final count = await getMemberCount(chatId);
      return count >= 100;
    } catch (e) {
      debugPrint('Check verification failed: $e');
      return false;
    }
  }

  /// Create or get a private chat between the current user and [targetUserId].
  static Future<String?> getOrCreatePrivateChat(String targetUserId) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return null;

    try {
      // Check for existing private chat manually
      final myConvs = await supabase
          .from('chat_participants')
          .select('chat_id')
          .eq('user_id', myId);

      final List myConvRows = List<dynamic>.from(myConvs);
      final chatIds = myConvRows.map((r) => r['chat_id'] as String).toList();

      if (chatIds.isNotEmpty) {
        final common = await supabase
            .from('chat_participants')
            .select('chat_id')
            .inFilter('chat_id', chatIds)
            .eq('user_id', targetUserId);

        final List commonRows = List<dynamic>.from(common);
        if (commonRows.isNotEmpty) {
          return commonRows.first['chat_id'] as String;
        }
      }

      final newConv = await supabase
          .from('chats')
          .insert({'type': 'private'})
          .select('id');
      final List newConvRows = List<dynamic>.from(newConv);
      if (newConvRows.isEmpty) return null;
      final chatId = newConvRows.first['id'] as String;

      await supabase.from('chat_participants').insert([
        {'chat_id': chatId, 'user_id': myId},
        {'chat_id': chatId, 'user_id': targetUserId},
      ]);

      return chatId;
    } catch (e) {
      debugPrint('getOrCreatePrivateChat failed: $e');
      return null;
    }
  }

  /// 创建群组会话
  static Future<String?> createGroupChat({
    required List<String> participantIds,
    String? title,
  }) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return null;

    try {
      // 1. 创建群组记录
      final newConv = await supabase
          .from('chats')
          .insert({'type': 'group', 'title': title})
          .select('id')
          .single();

      final chatId = newConv['id'] as String;

      // 2. 添加所有参与者 (包含自己)
      final allParticipants = {myId, ...participantIds};
      final List<Map<String, dynamic>> participantsData = allParticipants
          .map(
            (id) => {
              'chat_id': chatId,
              'user_id': id,
              'role': id == myId ? 'admin' : 'member',
            },
          )
          .toList();

      await supabase.from('chat_participants').insert(participantsData);

      return chatId;
    } catch (e) {
      debugPrint('createGroupChat failed: $e');
      return null;
    }
  }

  static Future<Map<String, Map<String, dynamic>>> fetchProfilesForChats(
    List<Map<String, dynamic>> chats,
    List<Map<String, dynamic>> participants,
    String myId,
  ) async {
    try {
      final chatIds = chats.map((c) => c['id'] as String).toList();
      if (chatIds.isEmpty) return {};

      // 1. Map chat IDs to other participant user IDs
      final cpResp = await supabase
          .from('chat_participants')
          .select('chat_id,user_id');

      final List cpRows = List<Map<String, dynamic>>.from(
        cpResp as List<dynamic>,
      );

      final Map<String, String> chatToOtherUser = {};
      final Set<String> allOtherUserIds = {};

      for (final row in cpRows) {
        final chatId = row['chat_id'] as String;
        final userId = row['user_id'] as String;
        chatToOtherUser[chatId] = userId;
        allOtherUserIds.add(userId);
      }

      if (allOtherUserIds.isEmpty) return {};

      // 2. Identify which profiles are NOT in the cache
      final Set<String> userIdsToFetch = allOtherUserIds
          .where((uid) => !_profileCache.containsKey(uid))
          .toSet();

      // 3. Fetch missing profiles from Supabase
      if (userIdsToFetch.isNotEmpty) {
        final profResp = await supabase
            .from('profiles')
            .select('id,username,avatar_url,gender,birthday')
            .inFilter('id', userIdsToFetch.toList());

        final List profRows = List<Map<String, dynamic>>.from(
          profResp as List<dynamic>,
        );

        for (final p in profRows) {
          final pMap = Map<String, dynamic>.from(p as Map);
          _profileCache[p['id'] as String] = pMap;
        }
      }

      // 4. Build the final map using the cache (now contains all required profiles)
      final Map<String, Map<String, dynamic>> chatProfileMap = {};
      chatToOtherUser.forEach((chatId, userId) {
        if (_profileCache.containsKey(userId)) {
          chatProfileMap[chatId] = _profileCache[userId]!;
        }
      });

      return chatProfileMap;
    } catch (e) {
      debugPrint('Failed to fetch profiles for chats: $e');
      return {};
    }
  }

  static Stream<List<Map<String, dynamic>>> getParticipantsStream(
    String userId,
  ) {
    return supabase
        .from('chat_participants')
        .stream(primaryKey: ['chat_id', 'user_id'])
        .eq('user_id', userId);
  }

  static Stream<List<Map<String, dynamic>>> getChatsStream({
    required List<String> chatIds,
    String? type,
  }) {
    if (chatIds.isEmpty) {
      return Stream.value([]);
    }

    return supabase.from('chats').stream(primaryKey: ['id']).map((data) {
      final filtered = data.where((c) {
        final id = c['id'] as String;
        final cType = c['type'] ?? 'private';
        final matchesType = type == null || cType == type;
        return chatIds.contains(id) && matchesType;
      }).toList();

      // Sort by updated_at descending to keep newest conversations at the top
      filtered.sort((a, b) {
        final aTime = DateTime.tryParse(a['updated_at'] ?? '') ?? DateTime(0);
        final bTime = DateTime.tryParse(b['updated_at'] ?? '') ?? DateTime(0);
        return bTime.compareTo(aTime);
      });

      return filtered;
    });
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

  /// 获取广场上的公开群聊
  static Stream<List<Map<String, dynamic>>> getPublicGroupsStream() {
    // Supabase .stream() returns a single-subscription stream by default.
    // Creating a new stream instance each time it's called ensures each
    // listener (like StreamBuilder) gets its own subscription.
    return supabase
        .from('chats')
        .stream(primaryKey: ['id'])
        .eq('type', 'group');
  }

  /// Join a group, checking for verification if needed.
  static Future<Map<String, dynamic>> joinGroup(String chatId) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return {'success': false, 'error': '未登录'};

    try {
      final needsV = await needsVerification(chatId);
      if (needsV) {
        // Create a verification request (placeholder for now: just return info)
        return {
          'success': false,
          'requires_verification': true,
          'message': '该群聊人数较多，需要群主验证',
        };
      }

      await supabase.from('chat_participants').insert({
        'chat_id': chatId,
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

      // Create chat
      await getOrCreatePrivateChat(peerId);
      return true;
    } catch (e) {
      debugPrint('Accept match failed: $e');
      return false;
    }
  }
}
