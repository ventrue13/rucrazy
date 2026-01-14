import 'package:flutter/material.dart';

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

              // 核心展示区域：使用 AnimatedSwitcher 实现丝滑切换
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        // 结合缩放和淡入淡出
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

              // 底部锁定的盲盒插位
              _buildLockedSlots(),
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
      key: const ValueKey(1), // 必须有 Key 才能让 AnimatedSwitcher 识别切换
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 盒子插画 (使用文字或图标模拟)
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
        // 拆解按钮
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
          // 背景装饰文字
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
              // 标签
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
              // 金句内容
              const Text(
                "“只要我不努力，老板就没法过上更好的生活。”",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              // 积分奖励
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
              // 收下惊喜按钮
              GestureDetector(
                onTap: () => setState(() => _isOpened = false),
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

  // 底部锁定的格子
  Widget _buildLockedSlots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        3,
        (index) => Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              width: 2,
              color: Colors.grey.shade300,
              style: BorderStyle.none,
            ), // 这里可以用虚线实现
          ),
          child: CustomPaint(
            painter: DashRectPainter(),
            child: const Icon(Icons.lock_outline, color: Colors.grey, size: 30),
          ),
        ),
      ),
    );
  }
}

// 虚线框绘制器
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
