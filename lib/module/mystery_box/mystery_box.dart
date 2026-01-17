import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'dart:math';

import 'calendar.dart';

class MysteryBoxPage extends StatefulWidget {
  const MysteryBoxPage({super.key});

  @override
  State<MysteryBoxPage> createState() => _MysteryBoxPageState();
}

class _MysteryBoxPageState extends State<MysteryBoxPage> {
  final _supabase = Supabase.instance.client;

  // 状态变量
  String status = "idle"; // idle, opening, result
  int openedCount = 0;
  final int maxCount = 3;
  bool _isLoading = true;

  // 奖励数据
  Map<String, dynamic>? _lastReward;
  List<Map<String, dynamic>> _pool = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// 核心加载逻辑：解决 Future.wait 类型推断问题
  Future<void> _loadData() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    final today = DateTime.now();
    final startOfToday = DateTime(
      today.year,
      today.month,
      today.day,
    ).toIso8601String();

    try {
      // 显式指定 <dynamic> 以处理 ResponsePostgrestBuilder 和 PostgrestFilterBuilder 的差异
      final List<dynamic> results = await Future.wait<dynamic>([
        _supabase
            .from('user_rewards_log')
            .select('id')
            .eq('user_id', userId)
            .gte('created_at', startOfToday)
            .count(),
        _supabase.from('blind_box_rewards').select(),
      ]);

      // 结果解构与强转
      final countRes = results[0] as PostgrestResponse;
      final poolData = results[1] as List<dynamic>;

      setState(() {
        openedCount = countRes.count;
        _pool = List<Map<String, dynamic>>.from(poolData);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("初始化加载失败: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// 开箱逻辑：概率算法 + 数据回写
  void _handleOpenBox() async {
    debugPrint("开箱中... $openedCount / $maxCount");
    if (openedCount >= maxCount || _pool.isEmpty) return;

    setState(() => status = "opening");

    // 1. 加权随机概率算法
    final randomVal = Random().nextDouble();
    double cumulative = 0.0;
    Map<String, dynamic> selected = _pool.last;

    for (var item in _pool) {
      cumulative += (item['probability'] ?? 0.0);
      if (randomVal <= cumulative) {
        selected = item;
        break;
      }
    }

    // 模拟动画
    await Future.delayed(const Duration(milliseconds: 1800));

    try {
      final userId = _supabase.auth.currentUser?.id;

      // 2. 写入获奖日志
      await _supabase.from('user_rewards_log').insert({
        'user_id': userId,
        'reward_id': selected['id'],
      });

      // 3. 如果是积分类型，更新用户表 (假设你已建立 profiles 表)
      if (selected['type'] == 'points') {
        // 这里建议使用 RPC 或先查询再更新，此处演示简单更新
        final profile = await _supabase
            .from('profiles')
            .select('points')
            .eq('id', userId!)
            .single();
        int newPoints = (profile['points'] ?? 0) + 100;
        await _supabase
            .from('profiles')
            .update({'points': newPoints})
            .eq('id', userId);
      }

      if (!mounted) return;
      setState(() {
        _lastReward = selected;
        status = "result";
        openedCount++;
      });
    } catch (e) {
      debugPrint("同步失败: $e");
      setState(() => status = "idle");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFA855F7)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: status == "result"
                    ? _buildResultView()
                    : _buildMainView(),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSquareBtn(
            Icons.arrow_back_ios_new,
            () => Navigator.pop(context),
          ),
          const Text(
            "精神盲盒 🎁",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
          _buildSquareBtn(Icons.calendar_month, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CalendarPage()),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMainView() {
    bool isOpening = status == "opening";
    bool isFull = openedCount >= maxCount;

    return Column(
      key: const ValueKey("main"),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBoxAnimation(isOpening),
        const SizedBox(height: 40),
        _buildCountBadge(),
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: _buildActionBtn(isOpening, isFull),
        ),
      ],
    );
  }

  Widget _buildBoxAnimation(bool isOpening) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 这里替换为你项目中的盲盒图片 [cite: 75]
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          transformAlignment: Alignment.center,
          transform: isOpening
              ? (Matrix4.identity()..scaleByDouble(1.5, 1.5, 1.5, 1.0))
              : Matrix4.identity(),
          child: Text(
            "📦",
            style: TextStyle(
              fontSize: 120, // 超大尺寸 Emoji
              shadows: [
                // 硬核黑色硬阴影效果
                Shadow(offset: Offset(10, 10), color: Colors.black),
              ],
            ),
          ),
        ),
        // “今日限定”标签 [cite: 75]
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFDE047),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(width: 2.5, color: Colors.black),
            ),
            child: const Text(
              "今日限定",
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCountBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        "今日已开启：$openedCount / $maxCount",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildResultView() {
    final rewardName = _lastReward?['name'] ?? "神秘惊喜";
    final rewardType = _lastReward?['type'] ?? "item";

    return Center(
      key: const ValueKey("result"),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 30),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(width: 4, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(8, 8), color: Color(0xFFA855F7)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("🎉", style: TextStyle(fontSize: 50)),
            const SizedBox(height: 15),
            Text(
              rewardType == 'points' ? "+100 积分" : "获得成就",
              style: const TextStyle(
                color: Color(0xFFA855F7),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "“ $rewardName ”",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 40),
            _buildLargeBlackBtn("收下奖励", () => setState(() => status = "idle")),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBtn(bool isOpening, bool isFull) {
    Color btnColor = isFull ? Colors.grey : const Color(0xFFA855F7);
    String btnText = isOpening ? "拆解中..." : (isFull ? "今日额度已满" : "立即开箱");

    return GestureDetector(
      onTap: (isOpening || isFull) ? null : _handleOpenBox,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        height: 75,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: btnColor,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(width: 4, color: Colors.black),
          boxShadow: isOpening
              ? null
              : const [BoxShadow(offset: Offset(0, 6), color: Colors.black)],
        ),
        child: Text(
          btnText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _buildSquareBtn(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(width: 2.5, color: Colors.black),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }

  Widget _buildLargeBlackBtn(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(30),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
