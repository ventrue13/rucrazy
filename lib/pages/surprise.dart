import 'package:flutter/material.dart';
import 'dart:math'; // 引入随机数库

class SurprisePage extends StatefulWidget {
  final VoidCallback onBack;
  const SurprisePage({super.key, required this.onBack});

  @override
  State<SurprisePage> createState() => _SurprisePageState();
}

class _SurprisePageState extends State<SurprisePage> {
  // 状态控制：false 为初始状态（盒子），true 为开盒后（惊喜内容）
  bool _isOpened = false;
  // 状态控制：是否正在播放拆解动画
  bool _isOpening = false;

  // --- 新增：精神状态图标库 (模拟卡通LOGO) ---
  final List<Map<String, dynamic>> _moodPool = [
    {
      'icon': Icons.sentiment_very_dissatisfied,
      'color': Colors.red,
      'name': '发疯',
    },
    {'icon': Icons.bedtime, 'color': Colors.purple, 'name': '躺平'},
    {'icon': Icons.spa, 'color': Colors.green, 'name': '佛系'},
    {'icon': Icons.bolt, 'color': Colors.amber, 'name': '焦虑'},
    {'icon': Icons.favorite, 'color': Colors.pink, 'name': '恋爱脑'},
    {'icon': Icons.psychology, 'color': Colors.blue, 'name': 'emo'},
  ];

  // --- 新增：底部三个插槽的状态 ---
  // null 代表未解锁 (显示锁)，非 null 代表已解锁的图标数据
  List<Map<String, dynamic>?> _slots = [null, null, null];

  void _openBox() async {
    setState(() => _isOpening = true);
    // 模拟拆解情绪的加载时间（1.5秒）
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() {
        _isOpening = false;
        _isOpened = true;
      });
    }
  }

  // --- 新增：处理“收下惊喜”的逻辑 ---
  void _handleAcceptSurprise() {
    setState(() {
      _isOpened = false; // 关闭弹窗

      // 1. 查找第一个是 null (空/锁定) 的位置
      int emptyIndex = _slots.indexOf(null);

      // 2. 如果还有空位，随机填入一个精神状态
      if (emptyIndex != -1) {
        final randomItem = _moodPool[Random().nextInt(_moodPool.length)];
        _slots[emptyIndex] = randomItem;
      } else {
        // (可选) 如果满了，你可以决定是替换最后一个，还是重置，这里暂时演示满了就不动了
        // 或者提示用户“收集槽已满”
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9EC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              // 顶部导航
              _buildAppBar(),
              const SizedBox(height: 40),

              // 核心展示区域
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        );
                      },
                  child: _isOpened ? _buildSurpriseView() : _buildInitialView(),
                ),
              ),

              // 底部盲盒插位 (这里改成了动态构建)
              _buildBottomSlots(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, size: 35),
          onPressed: widget.onBack,
        ),
        const Text(
          "精神盲盒 🎁",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  // 第一张图：初始状态
  Widget _buildInitialView() {
    return Column(
      key: const ValueKey(1),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Opacity(
          opacity: 0.1,
          child: Icon(
            Icons.inventory_2_outlined,
            size: 240,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "内含：反向鸡汤、发疯表情包、神秘惊喜",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _isOpening ? null : _openBox,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            decoration: BoxDecoration(
              color: _isOpening
                  ? Colors.grey.shade300
                  : const Color(0xFF82E0AA),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(width: 2.5, color: Colors.black),
              boxShadow: _isOpening
                  ? null
                  : [
                      const BoxShadow(
                        offset: Offset(4, 4),
                        color: Colors.black,
                      ),
                    ],
            ),
            child: Text(
              _isOpening ? "拆解情绪中..." : "开启盲盒",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 第二张图：开启后的惊喜内容
  Widget _buildSurpriseView() {
    return Container(
      key: const ValueKey(2),
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(width: 3, color: Colors.black),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Text(
              "SURPRISE",
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Colors.grey.shade100,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(width: 2, color: Colors.black),
                ),
                child: const Text(
                  "反向鸡汤",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                "“只要我不努力，老板就没法过上更好的生活。”",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(Icons.bolt, color: Colors.green, size: 28),
                  Text(
                    " 积分 +50",
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // --- 修改点：收下惊喜按钮触发 _handleAcceptSurprise ---
              GestureDetector(
                onTap: _handleAcceptSurprise,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "收下惊喜",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 修改点：底部的格子现在根据 _slots 状态渲染 ---
  Widget _buildBottomSlots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(3, (index) {
        final item = _slots[index];
        final isUnlocked = item != null;

        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: isUnlocked ? Colors.white : null,
            borderRadius: BorderRadius.circular(20), // 稍微圆一点
            border: isUnlocked
                ? Border.all(width: 3, color: Colors.black) // 解锁后是实线黑框
                : Border.all(
                    width: 2,
                    color: Colors.transparent,
                  ), // 锁定时由 CustomPaint 绘制虚线
          ),
          child: isUnlocked
              ? _buildUnlockedItem(item!)
              : CustomPaint(
                  painter: DashRectPainter(),
                  child: const Center(
                    child: Icon(
                      Icons.lock_outline,
                      color: Colors.grey,
                      size: 30,
                    ),
                  ),
                ),
        );
      }),
    );
  }

  // --- 新增：绘制解锁后的内容 ---
  Widget _buildUnlockedItem(Map<String, dynamic> item) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(item['icon'], color: item['color'], size: 35),
        const SizedBox(height: 4),
        Text(
          item['name'],
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

// 虚线框绘制器 (保持不变)
class DashRectPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(20),
        ),
      );

    double dashWidth = 8, dashSpace = 5, distance = 0;
    for (var i in path.computeMetrics()) {
      while (distance < i.length) {
        canvas.drawPath(i.extractPath(distance, distance + dashWidth), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
