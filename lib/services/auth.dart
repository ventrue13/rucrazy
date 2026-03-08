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
}
