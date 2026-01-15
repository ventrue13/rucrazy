import 'package:flutter/material.dart';
import 'dart:async';

import 'package:mad/pages/calendar.dart';

class BlindBoxPage extends StatefulWidget {
  final VoidCallback? onBack;
  const BlindBoxPage({super.key, this.onBack});

  @override
  State<BlindBoxPage> createState() => _BlindBoxPageState();
}

class _BlindBoxPageState extends State<BlindBoxPage> {
  // 模拟盲盒状态：idle (初始), opening (拆解中), result (结果展示)
  String status = "idle";
  int openedCount = 0; // 当前开启次数 [cite: 71]
  final int maxCount = 3; // 最大开启限制

  // 模拟奖励内容
  Map<String, String> reward = {
    "title": "神秘惊喜",
    "content": "获得“带薪发呆”勋章，\n疯值积分 +100！", // [cite: 73, 81]
  };

  // 点击开箱逻辑 [cite: 72, 73]
  void _handleOpenBox() async {
    if (openedCount >= maxCount) return;

    setState(() => status = "opening");

    // 模拟 1.8秒 的“暴力拆解”动画时间 [cite: 73]
    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;
    setState(() {
      status = "result";
      openedCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0), // 统一米黄色背景 [cite: 23]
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

  // 1. 顶部导航栏 (带空实现的右上角按钮)
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSquareBtn(
            Icons.arrow_back_ios_new,
            () => widget.onBack?.call(),
          ),
          const Text(
            "精神盲盒 🎁", //
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
          // 右上角按钮空实现
          _buildSquareBtn(Icons.calendar_month, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RewardCalendarPage(),
              ),
            );
          }),
        ],
      ),
    );
  }

  // 2. 主体视图 (包含箱子和开箱按钮) [cite: 75, 78]
  Widget _buildMainView() {
    bool isOpening = status == "opening";
    bool isFull = openedCount >= maxCount;

    return Column(
      key: const ValueKey("main"),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 盲盒箱子图片区域 [cite: 75]
        Stack(
          alignment: Alignment.center,
          children: [
            // 这里替换为你项目中的盲盒图片 [cite: 75]
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              transformAlignment: Alignment.center,
              transform: isOpening
                  ? (Matrix4.identity()..scale(1.5))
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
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
        ),
        const SizedBox(height: 40),
        // 次数统计标签
        Container(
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
        ),
        const SizedBox(height: 20),
        const Text(
          "内含：反向鸡汤、发疯表情包、神秘惊喜", //
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 40),
        // 开箱按钮 [cite: 78, 79, 80]
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: _buildActionBtn(isOpening, isFull),
        ),
      ],
    );
  }

  // 3. 结果视图 (image_7c2dc2) [cite: 81, 82]
  Widget _buildResultView() {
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
          ], // 紫色硬阴影
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("✨", style: TextStyle(fontSize: 50)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                "神秘惊喜",
                style: TextStyle(
                  color: Color(0xFFA855F7),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              "“ ${reward['content']} ”", // [cite: 81]
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            _buildLargeBlackBtn(
              "收下惊喜",
              () => setState(() => status = "idle"),
            ), // [cite: 82]
          ],
        ),
      ),
    );
  }

  // 辅助组件：开箱大按钮 (处理 image_7c2da6 的变色和文字切换)
  Widget _buildActionBtn(bool isOpening, bool isFull) {
    Color btnColor = isFull
        ? Colors.grey
        : const Color(0xFFA855F7); // 满额置灰，否则紫色 [cite: 79]
    String btnText = isOpening ? "暴力拆解中..." : (isFull ? "今日额度已满" : "立即开箱"); //

    return GestureDetector(
      onTap: (isOpening || isFull) ? null : _handleOpenBox,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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

  // 通用辅助组件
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
