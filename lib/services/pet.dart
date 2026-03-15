import 'package:flutter/material.dart';
import 'auth.dart';

/// 宠物系统服务类：管理宠物配置、日志及状态
class PetService {
  /// 获取所有宠物配置
  static Future<List<Map<String, dynamic>>> fetchPetConfigs() async {
    try {
      final response = await supabase.from('pet_config').select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint("获取宠物配置失败: $e");
      return [];
    }
  }

  /// 记录宠物互动日志
  static Future<void> logPetAction({
    required String petId,
    required String actionType,
    required int value,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await supabase.from('pet_logs').insert({
        'user_id': userId,
        'pet_id': petId,
        'action_type': actionType,
        'value': value,
      });
    } catch (e) {
      debugPrint("记录宠物互动失败: $e");
    }
  }

  /// 获取用户的宠物状态流（实时）
  static Stream<List<Map<String, dynamic>>> petStatusStream() {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return const Stream.empty();

    return supabase
        .from('pet_logs')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }
}
