import 'package:flutter/material.dart';
import 'dart:math' as math;

class CyberOceanPage extends StatefulWidget {
  const CyberOceanPage({super.key});

  @override
  State<CyberOceanPage> createState() => _CyberOceanPageState();
}

class _CyberOceanPageState extends State<CyberOceanPage>
    with TickerProviderStateMixin {
  // 交互状态定义
  String interaction = "idle"; // idle, fishing, caught, reading, writing
  bool isHistoryView = false; // 是否处于历史记录视图

  // 模拟数据
  int totalBottles = 12842;
  int myPublished = 12;
  int pickedCount = 8;

  // 模拟历史记录 [cite: 10]
  final List<Map<String, dynamic>> historyBottles = [
    {
      "id": 1,
      "content": "今天又被甲方气到了，什么时候才能发财啊！",
      "date": "2025-12-01",
      "age": 40,
    },
    {
      "id": 2,
      "content": "好想去海边大喊三声，但我现在在写PPT。",
      "date": "2026-01-10",
      "age": 5,
    },
  ];

  // 垂钓逻辑 [cite: 45]
  void _handleFish() async {
    setState(() => interaction = "fishing");
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => interaction = "caught");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 背景采用 Demo 中的浅蓝色 [cite: 46]
      backgroundColor: const Color(0xFFE6F4FF),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 10),
                if (!isHistoryView) _buildStatsPanel(),
                Expanded(
                  child: isHistoryView ? _buildHistoryList() : _buildSeaView(),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
          // 覆盖层弹窗逻辑
          if (interaction == "caught") _buildCaughtDialog(),
          if (interaction == "reading" || interaction == "writing")
            _buildPaperView(),
        ],
      ),
    );
  }

  // 1. 顶部导航 [cite: 46]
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
            "赛博海洋 🌊",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
          _buildSquareBtn(
            isHistoryView ? Icons.waves : Icons.history,
            () => setState(() => isHistoryView = !isHistoryView),
            isPrimary: true,
          ),
        ],
      ),
    );
  }

  // 2. 统计面板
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
            _buildStatItem("我的发布：", myPublished.toString(), Colors.orange),
            _buildStatItem("已被捞起：", pickedCount.toString(), Colors.green),
          ],
        ),
      ),
    );
  }

  // 3. 海洋主视图 [cite: 48, 50]
  Widget _buildSeaView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 动态切换中心形象
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: interaction == "fishing"
              ? _buildFishingIcon() // 🎣 状态
              : _buildIdleBottle(), // 🧴 状态
        ),
        const SizedBox(height: 60),
        // 操作按钮组 [cite: 51]
        if (interaction == "idle")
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
                  () => setState(() => interaction = "writing"),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // 4. “勾住了”弹窗 [cite: 52, 53]
  Widget _buildCaughtDialog() {
    return Container(
      color: Colors.black.withOpacity(0.4),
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
              () => setState(() => interaction = "reading"),
            ),
            const SizedBox(height: 15),
            _buildDialogBtn(
              "扔回大海 (否)",
              Colors.white,
              () => setState(() => interaction = "idle"),
              isPlain: true,
            ),
          ],
        ),
      ),
    );
  }

  // 5. 纸张视图 (阅读/书写) [cite: 55, 56, 58, 60]
  Widget _buildPaperView() {
    bool isReading = interaction == "reading";
    return Container(
      color: const Color(0xFFFDFCF0),
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFCF8E8),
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
                    () => setState(() => interaction = "idle"),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    isReading
                        ? "“ 今天的风很大，我想如果能像卡皮巴拉一样稳定就好了。祝捡到这封信的人今晚好梦。 ”"
                        : "在信纸上留下你的秘密...",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.8,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
              Center(
                child: _buildLargeBtn(
                  isReading ? "合上信纸" : "投掷出去",
                  isReading ? Colors.black : const Color(0xFF60A5FA),
                  isReading ? Icons.check : Icons.send,
                  () => setState(() => interaction = "idle"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 辅助小组件 ---

  Widget _buildIdleBottle() {
    return const Text(
      "🧴",
      key: ValueKey("idle"),
      style: TextStyle(fontSize: 160),
    );
  }

  Widget _buildFishingIcon() {
    return const Column(
      key: ValueKey("fishing"),
      children: [
        Text("🎣", style: TextStyle(fontSize: 120)),
        SizedBox(height: 10),
        CircularProgressIndicator(color: Colors.black, strokeWidth: 6),
      ],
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

  // 1. 在类中新增一个文字腐烂处理函数 (参考 React 版本的 rotText) [cite: 4, 5]
  String _applyRotText(String text, int ageInDays) {
    if (ageInDays <= 0) return text;
    // 腐烂概率随天数增加，最高 80% [cite: 5]
    double rotProbability = (ageInDays * 0.15).clamp(0.0, 0.8);
    math.Random random = math.Random();

    return text
        .split('')
        .map((char) {
          if (char == ' ' ||
              char == '，' ||
              char == '。' ||
              char == '？' ||
              char == '！')
            return char;
          return random.nextDouble() < rotProbability ? '□' : char;
        })
        .join('');
  }

  // 2. 替换原有的 _buildHistoryList 函数 [cite: 61, 62, 63]
  Widget _buildHistoryList() {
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
            border: Border.all(
              color: Colors.black,
              width: 1.5,
              style:
                  BorderStyle.solid, // Flutter 原生不支持虚线，此处建议用自定义 painter 或简单实线
            ),
          ),
          child: const Text(
            "提示：瓶中的字迹会随收集的时间增多而腐烂呢...",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 循环渲染历史卡片
        ...historyBottles.map((b) {
          int age = b['age'];
          bool isRotten = age > 30; // 超过30天显示腐烂警告

          return Container(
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
                      "捡到日期: ${b['date']}",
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
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        "“ ${_applyRotText(b['content'], age)} ”",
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
                      color: Colors.red.withOpacity(0.05),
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
          );
        }),
      ],
    );
  }
}
