import 'package:flutter/material.dart';
import 'auth.dart';

class PostService {
  static Future<List<Map<String, dynamic>>> fetchPosts(String? userId) async {
    try {
      final data = await supabase
          .from('post_main')
          .select('*, profiles(*), post_likes(user_id)')
          .or('expires_at.is.null,expires_at.gt.now()')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(data).map((post) {
        final List likes = post['post_likes'] ?? [];
        final isLiked =
            userId != null && likes.any((l) => l['user_id'] == userId);
        return {...post, "isLiked": isLiked};
      }).toList();
    } catch (e) {
      debugPrint("获取动态失败: $e");
      return [];
    }
  }

  static Future<bool> toggleLike(
    Map<String, dynamic> post,
    String userId,
  ) async {
    final postId = post['id'];
    final bool currentlyLiked = post['isLiked'];

    try {
      if (currentlyLiked) {
        await supabase.from('post_likes').delete().match({
          'post_id': postId,
          'user_id': userId,
        });
      } else {
        await supabase.from('post_likes').insert({
          'post_id': postId,
          'user_id': userId,
        });
      }
      await supabase
          .from('post_main')
          .update({'like_count': post['like_count']})
          .eq('id', postId);
      return true;
    } catch (e) {
      debugPrint("Toggle like failed: $e");
      return false;
    }
  }
}
