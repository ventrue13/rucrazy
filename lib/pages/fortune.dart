import 'package:flutter/material.dart';

class FortunePage extends StatefulWidget {
  const FortunePage({super.key});

  @override
  State<FortunePage> createState() => _FortunePageState();
}

class _FortunePageState extends State<FortunePage> {
  // 当前选中的 Tag
  String selectedTag = "摸鱼成功率";
  final List<String> tags = ["摸鱼成功率", "论文发疯指数", "甩锅安全度", "心动概率"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 背景采用浅橙色调
      backgroundColor: const Color(0xFFFFF7ED),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildAppBar(),
            const SizedBox(height: 20),

            // 1. 顶部可选择的 Tag 栏
            _buildTagBar(),

            const SizedBox(height: 30),

            // 2. 运势核心卡片
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildFortuneCard(),
              ),
            ),

            // 3. 底部双按钮 (留空实现)
            _buildBottomButtons(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // 顶部导航栏
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildSquareBtn(
            Icons.arrow_back_ios_new,
            () => Navigator.pop(context),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "赛博运势 🔮",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
              Container(height: 6, width: 100, color: Color(0xFFFB923C)),
            ],
          ),
        ],
      ),
    );
  }

  // 可切换的 Tag 栏
  Widget _buildTagBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: tags.map((tag) {
          bool isSelected = selectedTag == tag;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => selectedTag = tag),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFB923C) : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(width: 2.5, color: Colors.black),
                  boxShadow: isSelected
                      ? null
                      : const [
                          BoxShadow(offset: Offset(4, 4), color: Colors.black),
                        ],
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // 核心运势卡片 (还原 image_7cb812)
  Widget _buildFortuneCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(width: 4, color: Colors.black),
        boxShadow: const [
          BoxShadow(offset: Offset(10, 10), color: Color(0xFFFB923C)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 卡片左上角标志
          _buildCardBadge("文字签文"),
          const SizedBox(height: 30),

          // 主标题
          const Text(
            "大吉 · 宜横着走",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFB923C),
              decoration: TextDecoration.underline,
              decorationThickness: 2,
            ),
          ),
          const SizedBox(height: 25),

          // 签文内容
          const Text(
            "“ 今日宇宙能量显示：在工位发呆不会被发现，建议大胆尝试。 ”",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 30),

          // 虚线框 - 语音解读
          _buildVoiceInterpretation(),

          const SizedBox(height: 30),
          const Divider(thickness: 3, color: Colors.black),
          const SizedBox(height: 15),

          // 指数百分比
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$selectedTag指数",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const Text(
                "99.9%",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFB923C),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 辅助组件：卡片标签
  Widget _buildCardBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 2, color: Colors.black),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  // 辅助组件：虚线风格的语音解读框
  Widget _buildVoiceInterpretation() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          width: 2,
          color: Colors.black,
          style: BorderStyle.solid, // Flutter原生不支持虚线，这里用实线加深色感
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.volume_up, size: 16),
              SizedBox(width: 8),
              Text(
                "语音解读 (模拟)",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            "霸总音：听着，今天你只管发呆，天塌下来我顶着。",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // 底部动作按钮
  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _buildActionBtn(
              "好友改运",
              const Color(0xFFFDE047),
              Icons.refresh,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: _buildActionBtn(
              "集体算卦PK",
              Colors.black,
              Icons.bolt,
              textColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // 辅助组件：动作按钮
  Widget _buildActionBtn(
    String label,
    Color color,
    IconData icon, {
    Color textColor = Colors.black,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 3, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // 辅助组件：方块返回按钮
  Widget _buildSquareBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 2.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(2, 2), color: Colors.black),
          ],
        ),
        child: Icon(icon, size: 20, color: Colors.black),
      ),
    );
  }
}
