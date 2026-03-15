import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 全局 Supabase 客户端 getter
SupabaseClient get supabase => Supabase.instance.client;

class AuthService {
  static SupabaseClient get _supabase => supabase;

  static User? get currentUser => _supabase.auth.currentUser;

  static Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  static Future<Map<String, dynamic>?> getProfile(String userId) async {
    return await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
  }

  static Future<bool> isProfileCompleted(String userId) async {
    final profile = await _supabase
        .from('profiles')
        .select('profile_completed')
        .eq('id', userId)
        .maybeSingle();
    return profile != null && profile['profile_completed'] == true;
  }

  /// Delete the current user's account and all associated data.
  static Future<bool> deleteAccount() async {
    try {
      final res = await supabase.rpc('delete_user_account');
      final success = (res is Map && res['success'] == true);
      if (success) {
        await signOut();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  /// Update the current user's profile information.
  /// Handles custom_id update frequency limit (once a month).
  static Future<Map<String, dynamic>> updateProfile({
    String? username,
    String? bio,
    String? gender,
    String? avatarUrl,
    String? phone,
    String? customId,
  }) async {
    final user = currentUser;
    if (user == null) return {'success': false, 'error': '未登录'};

    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (username != null) updates['username'] = username;
      if (bio != null) updates['bio'] = bio;
      if (gender != null) updates['gender'] = gender;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
      if (phone != null) updates['phone'] = phone;

      if (customId != null && customId.isNotEmpty) {
        // Fetch current profile to check last custom_id update time
        final profile = await getProfile(user.id);
        if (profile != null) {
          final lastUpdate = profile['last_custom_id_update_at'];
          if (lastUpdate != null) {
            final lastDate = DateTime.parse(lastUpdate.toString());
            final now = DateTime.now();
            final difference = now.difference(lastDate).inDays;

            // Check if updated in the last 30 days
            if (difference < 30) {
              return {
                'success': false,
                'error': '自定义 ID 每月只能修改两次，请 ${30 - difference} 天后再试',
              };
            }
          }
        }
        updates['custom_id'] = customId;
        updates['last_custom_id_update_at'] = DateTime.now().toIso8601String();
      }

      await _supabase.from('profiles').update(updates).eq('id', user.id);
      return {'success': true};
    } catch (e) {
      debugPrint('Update profile failed: $e');
      if (e.toString().contains('profiles_custom_id_key')) {
        return {'success': false, 'error': '该自定义 ID 已被占用'};
      }
      return {'success': false, 'error': '更新失败: $e'};
    }
  }
}
