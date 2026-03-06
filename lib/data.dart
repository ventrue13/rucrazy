import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 全局 Supabase 客户端 getter
SupabaseClient get supabase => Supabase.instance.client;

/// 测试图片, 占位符
final String testImageUrl =
    "https://mexfhfszeqhfcjzdwfgh.supabase.co/storage/v1/object/public/test/idle.png";

/// Create or get a private conversation between the current user and [targetUserId].
/// Returns the conversation id or null on failure.
Future<String?> getOrCreatePrivateConversation(String targetUserId) async {
  final myId = supabase.auth.currentUser?.id;
  if (myId == null) return null;

  try {
    // Prefer server-side RPC if available (atomic, avoids races). Falls back to
    // client-side implementation below when the RPC is not present or fails.
    try {
      final rpcRes = await supabase.rpc('get_or_create_conversation', params: {
        'target_user_id': targetUserId,
      });

      // rpc may return a map or a list depending on function definition / client
      if (rpcRes != null) {
        if (rpcRes is List && rpcRes.isNotEmpty) {
          final first = rpcRes.first;
          if (first is Map && first['id'] != null) {
            return first['id'] as String;
          }
        } else if (rpcRes is Map && rpcRes['id'] != null) {
          return rpcRes['id'] as String;
        } else if (rpcRes is String) {
          // function might return uuid directly as text
          return rpcRes;
        }
      }
    } catch (rpcErr) {
      debugPrint('RPC get_or_create_conversation failed, falling back: $rpcErr');
      // continue to client-side fallback
    }

    // 1) Find existing private conversation where both users participate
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

    // 2) No existing conversation, create one
    final newConv = await supabase
        .from('conversations')
        .insert({'type': 'private'}).select('id');
    final List newConvRows = List<dynamic>.from(newConv);
    if (newConvRows.isEmpty) return null;
    final convId = newConvRows.first['id'] as String;

    // 3) Insert participants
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
