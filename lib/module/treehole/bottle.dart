import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../data.dart'; // 确保路径正确
import 'bottle_detail.dart'; // 确保路径正确

/// 漂流瓶交互状态枚举
enum BottleInteraction {
  idle, // 初始状态/主界面
  fishing, // 正在打捞
  caught, // 捞到了瓶子（待打开）
  reading, // 正在阅读捡到的瓶子
  writing, // 正在写新瓶子
}

class BottlePage extends StatefulWidget {
  const BottlePage({super.key});

  @override
  State<BottlePage> createState() => _BottlePageState();
}

class _BottlePageState extends State<BottlePage> with TickerProviderStateMixin {
  final _contentController = TextEditingController();

  // --- 状态管理 (保留新功能的 State 结构) ---
  BottleInteraction _currentStatus = BottleInteraction.idle;
  bool isHistoryView = false;

  Map<String, dynamic>? currentBottle; // 当前捞到的瓶子内容
  List<Map<String, dynamic>> myPublishedBottles = [];
  List<Map<String, dynamic>> myPickedBottles = [];

  int totalBottles = 0;

  // 1. 新增：动画控制器
  late AnimationController _fishingController;

  @override
  void initState() {
    super.initState();
    // 2. 修改：初始化动画控制器 (周期 1.5秒)
    _fishingController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fetchHistory();
  }

  @override
  void dispose() {
    // 3. 修改：销毁控制器
    _fishingController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  /// 获取历史记录 (新功能逻辑)
  Future<void> _fetchHistory() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      // 查询我发布的瓶子
      final published = await supabase
          .from('drift_bottles')
          .select()
          .eq('sender_id', userId)
          .order('created_at', ascending: false);

      // 查询我捡到的瓶子
      final picked = await supabase
          .from('drift_bottles')
          .select()
          .eq('picked_by', userId)
          .order('picked_at', ascending: false);

      // 更新总数
      final total = await supabase.from('drift_bottles').select('id').count();

      if (mounted) {
        setState(() {
          myPublishedBottles = List<Map<String, dynamic>>.from(published);
          myPickedBottles = List<Map<String, dynamic>>.from(picked);
          totalBottles = total.count;
        });
      }
    } catch (e) {
      debugPrint("获取历史失败: $e");
    }
  }

  /// 4. 修改：打捞逻辑 (增加动画控制 start/stop)
  void _handleFish() async {
    setState(() => _currentStatus = BottleInteraction.fishing);
    _fishingController.repeat(); // 开始播放扩散动画循环

    final userId = supabase.auth.currentUser?.id;

    try {
      await Future.delayed(const Duration(milliseconds: 1800));

      // 寻找状态为 floating 的瓶子
      final response = await supabase
          .from('drift_bottles')
          .select()
          .eq('status', 'floating')
          .neq('sender_id', userId as Object) // 不捞自己的
          .limit(15);

      final List bottles = response;

      // 停止并重置动画
      _fishingController.stop();
      _fishingController.reset();

      if (bottles.isNotEmpty) {
        final selected = bottles[math.Random().nextInt(bottles.length)];

        // 更新为已捡起状态
        await supabase
            .from('drift_bottles')
            .update({
              'status': 'picked',
              'picked_by': userId,
              'picked_at': DateTime.now().toIso8601String(),
            })
            .eq('id', selected['id']);

        setState(() {
          currentBottle = selected;
          _currentStatus = BottleInteraction.caught;
        });
        _fetchHistory();
      } else {
        setState(() => _currentStatus = BottleInteraction.idle);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("海上风平浪静，没有捞到瓶子...")));
        }
      }
    } catch (e) {
      // 出错时也要停止动画
      _fishingController.stop();
      _fishingController.reset();
      setState(() => _currentStatus = BottleInteraction.idle);
      debugPrint("打捞错误: $e");
    }
  }

  /// 投掷逻辑 (新功能逻辑)
  void _handleThrow() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;
    final userId = supabase.auth.currentUser?.id;

    try {
      await supabase.from('drift_bottles').insert({
        'sender_id': userId,
        'content': content,
        'status': 'floating',
      });

      _contentController.clear();
      setState(() => _currentStatus = BottleInteraction.idle);
      _fetchHistory();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("瓶子带着你的秘密飘走了...")));
      }
    } catch (e) {
      debugPrint("扔瓶子失败: $e");
    }
  }

  // --- UI 构建 (恢复 bottle_old.dart 的样式结构) ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 恢复旧版浅蓝色背景
      backgroundColor: const Color(0xFFE6F4FF),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 10),
                // 只有在非历史视图且非阅读/书写状态时显示统计
                if (!isHistoryView && _currentStatus == BottleInteraction.idle)
                  _buildStatsPanel(),
                Expanded(
                  child: isHistoryView ? _buildHistoryList() : _buildSeaView(),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
          // 覆盖层弹窗逻辑
          if (_currentStatus == BottleInteraction.caught) _buildCaughtDialog(),
          if (_currentStatus == BottleInteraction.reading ||
              _currentStatus == BottleInteraction.writing)
            _buildPaperView(),
        ],
      ),
    );
  }

  // 1. 顶部导航 (旧版样式)
  Widget _buildHeader() {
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
            "漂流瓶 🌊",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
          _buildSquareBtn(isHistoryView ? Icons.waves : Icons.history, () {
            setState(() {
              isHistoryView = !isHistoryView;
              // 切换视图时重置非关键状态
              if (_currentStatus != BottleInteraction.fishing) {
                _currentStatus = BottleInteraction.idle;
              }
            });
          }, isPrimary: true),
        ],
      ),
    );
  }

  // 2. 统计面板 (旧版样式，对接新数据)
  Widget _buildStatsPanel() {
    return Align(
      alignment: Alignment.topRight,
      child: Container(
        margin: const EdgeInsets.only(right: 20),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 4, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildStatItem("海中存量：", totalBottles.toString(), Colors.blue),
            _buildStatItem(
              "我的发布：",
              myPublishedBottles.length.toString(),
              Colors.orange,
            ),
            _buildStatItem(
              "已被捞起：",
              myPickedBottles.length.toString(),
              Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  // 3. 海洋主视图 (旧版样式，对接新状态)
  Widget _buildSeaView() {
    // 如果正在书写或阅读，海洋视图实际上被遮罩挡住了，这里只需处理 idle 和 fishing
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 动态切换中心形象
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _currentStatus == BottleInteraction.fishing
              ? _buildFishingIcon() // 🎣 状态
              : _buildIdleBottle(), // 🧴 状态
        ),
        const SizedBox(height: 60),
        // 操作按钮组
        if (_currentStatus == BottleInteraction.idle)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              children: [
                _buildLargeBtn(
                  "开始垂钓",
                  const Color(0xFF60A5FA),
                  Icons.anchor,
                  _handleFish,
                ),
                const SizedBox(height: 20),
                _buildLargeBtn(
                  "投入瓶子",
                  Colors.white,
                  Icons.add,
                  () => setState(
                    () => _currentStatus = BottleInteraction.writing,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // 4. “勾住了”弹窗 (旧版样式)
  Widget _buildCaughtDialog() {
    return Container(
      color: Colors.black.withValues(alpha: 0.4),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.all(40),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(width: 4, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(12, 12), color: Colors.black),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("🦈", style: TextStyle(fontSize: 70)),
            const SizedBox(height: 20),
            const Text(
              "勾住了一个瓶子！",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 40),
            _buildDialogBtn(
              "开启秘密 (是)",
              const Color(0xFF60A5FA),
              () => setState(() => _currentStatus = BottleInteraction.reading),
            ),
            const SizedBox(height: 15),
            _buildDialogBtn(
              "扔回大海 (否)",
              Colors.white,
              () => setState(() => _currentStatus = BottleInteraction.idle),
              isPlain: true,
            ),
          ],
        ),
      ),
    );
  }

  // 5. 纸张视图 (阅读/书写 复用旧版样式)
  Widget _buildPaperView() {
    bool isReading = _currentStatus == BottleInteraction.reading;

    // 如果是阅读模式，内容来自 currentBottle；如果是书写模式，使用 controller
    String displayText = isReading
        ? (currentBottle?['content'] ?? "（瓶子是空的？）")
        : "";

    return Container(
      color: const Color(0xFFFDFCF0), // 全屏纸张底色
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFCF8E8), // 信纸颜色
            borderRadius: BorderRadius.circular(12),
            border: Border.all(width: 4, color: Colors.black),
            boxShadow: const [
              BoxShadow(offset: Offset(8, 8), color: Colors.black),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isReading ? "海洋的回响" : "书写心情",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  _buildCircleBtn(
                    Icons.close,
                    () =>
                        setState(() => _currentStatus = BottleInteraction.idle),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Expanded(
                child: isReading
                    ? SingleChildScrollView(
                        child: Text(
                          "“ $displayText ”",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.8,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : TextField(
                        controller: _contentController,
                        maxLines: 10,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.8,
                          fontStyle: FontStyle.italic,
                        ),
                        decoration: const InputDecoration(
                          hintText: "在信纸上留下你的秘密...",
                          border: InputBorder.none,
                        ),
                      ),
              ),
              Center(
                child: _buildLargeBtn(
                  isReading ? "合上信纸" : "投掷出去",
                  isReading ? Colors.black : const Color(0xFF60A5FA),
                  isReading ? Icons.check : Icons.send,
                  isReading
                      ? () => setState(
                          () => _currentStatus = BottleInteraction.idle,
                        )
                      : _handleThrow, // 绑定发送事件
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 历史记录列表 (旧版样式 + 腐烂效果) ---

  // 腐烂算法
  String _applyRotText(String text, int ageInDays) {
    if (ageInDays <= 0) return text;
    // 腐烂概率随天数增加，最高 80%
    double rotProbability = (ageInDays * 0.05).clamp(
      0.0,
      0.8,
    ); // 稍微调低一点概率让短期更易读
    math.Random random = math.Random();

    return text
        .split('')
        .map((char) {
          const punctuation = ' ，。？！';
          return (!punctuation.contains(char) &&
                  random.nextDouble() < rotProbability)
              ? '□'
              : char;
        })
        .join('');
  }

  Widget _buildHistoryList() {
    // 决定显示哪种列表 (如果是"我的发布"，则不显示腐烂效果，且逻辑略有不同)
    // 这里为了简化，我们假设历史视图主要展示"捡到的瓶子"，
    // 或者你可以加个 Tab 切换 "我捡到的" 和 "我扔出的"。
    // 基于上下文，myPickedBottles 是主要展示对象。
    final bottles = myPickedBottles;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          "收集的历史记录",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 20),

        // 顶部的虚线提示框
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFE0), // 浅黄色背景
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black, width: 1.5),
          ),
          child: const Text(
            "提示：点击卡片可查看详情。瓶中的字迹会随收集的时间增多而腐烂呢...",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ),
        const SizedBox(height: 20),

        if (bottles.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 50),
              child: Text("你的日志空空如也...", style: TextStyle(color: Colors.grey)),
            ),
          ),

        // 循环渲染历史卡片
        ...bottles.map((b) {
          // 计算保存天数
          final pickedAt = b['picked_at'] != null
              ? DateTime.parse(b['picked_at'])
              : DateTime.now();
          final age = DateTime.now().difference(pickedAt).inDays;

          bool isRotten = age > 30; // 超过30天显示腐烂警告

          return GestureDetector(
            // --- 修改点：添加点击跳转 ---
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BottleDetailPage(
                    bottle: b,
                    isMine: false, // 既然是 picked list，就不是我写的
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 25),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(width: 3, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(6, 6), color: Colors.black),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 头部：日期和保存天数
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "捡到日期: ${pickedAt.toString().split(' ')[0]}",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black26,
                        ),
                      ),
                      Text(
                        "已保存 $age 天",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // 正文内容：带左侧蓝色装饰条和腐烂文字
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 4,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          "“ ${_applyRotText(b['content'] ?? '', age)} ”",
                          maxLines: 2, // 列表页限制行数
                          overflow: TextOverflow.ellipsis, // 超出省略
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4B5563),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // 腐烂警告标识
                  if (isRotten) ...[
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 14,
                            color: Colors.redAccent,
                          ),
                          SizedBox(width: 5),
                          Text(
                            "内容已被腐烂了呢",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // --- 辅助小组件 (旧版样式) ---

  Widget _buildIdleBottle() {
    return const Text(
      "🧴",
      key: ValueKey("idle"),
      style: TextStyle(fontSize: 160),
    );
  }

  // 5. 修改：钓鱼图标构建函数 (实现放大+透明度渐变效果)
  Widget _buildFishingIcon() {
    return AnimatedBuilder(
      animation: _fishingController,
      builder: (context, child) {
        // value: 0.0 -> 1.0
        return Opacity(
          opacity: 1.0 - _fishingController.value, // 透明度：1 -> 0 (逐渐消失)
          child: Transform.scale(
            scale:
                1.0 + (_fishingController.value * 0.8), // 大小：1.0 -> 1.8 (逐渐放大)
            child: const Text(
              "🎣",
              key: ValueKey("fishing"),
              style: TextStyle(fontSize: 120),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeBtn(
    String text,
    Color bg,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(width: 4, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(6, 6), color: Colors.black),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: bg == Colors.white ? Colors.black : Colors.white),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: bg == Colors.white ? Colors.black : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogBtn(
    String text,
    Color bg,
    VoidCallback onTap, {
    bool isPlain = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(width: isPlain ? 2 : 4, color: Colors.black),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: isPlain ? Colors.grey : Colors.white,
            decoration: isPlain ? TextDecoration.underline : null,
          ),
        ),
      ),
    );
  }

  Widget _buildSquareBtn(
    IconData icon,
    VoidCallback onTap, {
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFF3B82F6) : Colors.white,
          border: Border.all(width: 2, color: Colors.black),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(offset: Offset(2, 2), color: Colors.black),
          ],
        ),
        child: Icon(
          icon,
          color: isPrimary ? Colors.white : Colors.black,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildCircleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(width: 2, color: Colors.black),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}
