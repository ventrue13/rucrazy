import 'package:flutter/material.dart';
import 'auth.dart';

/// 盲盒/奖励系统服务类：管理盲盒奖励及用户领取记录
class RewardService {
  /// 获取所有可领取的奖励定义
  static Future<List<Map<String, dynamic>>> fetchRewardDefinitions() async {
    try {
      final response = await supabase.from('blind_box_rewards').select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint("获取奖励定义失败: $e");
      return [];
    }
  }

  /// 记录用户领取奖励
  static Future<bool> logRewardRedemption({
    required int rewardId,
    required String rewardType,
    required int amount,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      await supabase.from('user_rewards_log').insert({
        'user_id': userId,
        'reward_id': rewardId,
        'reward_type': rewardType,
        'amount': amount,
      });
      return true;
    } catch (e) {
      debugPrint("记录奖励领取失败: $e");
      return false;
    }
  }
}
