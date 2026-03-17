import 'package:supabase_flutter/supabase_flutter.dart';

/// 蜂值指数计算器
class CrazyCalculator {
  static final _supabase = Supabase.instance.client;

  /// 计算用户的当前蜂值指数 (0-100)
  ///
  /// 公式可以根据需求调整：
  /// - 基础分: 来自今日运势 (40%)
  /// - 活跃分: 在线时长、评论、点赞 (30%)
  /// - 行为分: 今天的打卡次数与标签 (30%)
  static Future<int> calculateCrazyValue(String userId) async {
    try {
      final now = DateTime.now();
      final today = now.toIso8601String().split('T')[0];

      // 1. 获取基础运势分
      final profileData = await _supabase
          .from('profiles')
          .select('today_fortune')
          .eq('id', userId)
          .single();

      final fortune = profileData['today_fortune'] as Map<String, dynamic>?;
      final int baseScore = fortune?['score'] ?? 50;

      // 2. 获取今日活跃数据 (模拟在线时长与互动)
      // 在实际项目中，这里可以从 user_logs 或 post_comments/post_likes 中查询
      final interactions = await _supabase
          .from('post_comments')
          .select('id')
          .eq('user_id', userId)
          .gte('created_at', today);

      final int activeScore = (interactions.length * 5).clamp(0, 30);

      // 3. 获取打卡加成
      final checkIns = await _supabase
          .from('check_ins')
          .select('crazy_value')
          .eq('user_id', userId)
          .eq('check_in_date', today);

      final int checkInScore = (checkIns.length * 10).clamp(0, 30);

      // 综合计算
      // 这里的权重分配：运势(40%) + 活跃(30%) + 打卡(30%)
      final double finalValue = (baseScore * 0.4) + activeScore + checkInScore;

      return finalValue.round().clamp(0, 100);
    } catch (e) {
      return 50; // 默认值
    }
  }

  /// 获取对应蜂值的描述文字
  static String getStatusText(int value) {
    if (value >= 90) return "极度发疯";
    if (value >= 70) return "略微狂躁";
    if (value >= 40) return "情绪稳定";
    if (value >= 20) return "略显颓废";
    return "完全断电";
  }
}
