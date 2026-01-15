import 'package:flutter/material.dart';

enum PetType {
  capybara("卡皮巴拉", "🦫", 100, 100, 100),
  chick("发疯小鸡", "🐥", 80, 45, 20),
  panda("摆烂熊猫", "🐼", 90, 10, 5),
  elephant("emo小象", "🐘", 50, 30, 40);

  final String label;
  final String emoji;
  final int initialHunger;
  final int initialJoy;
  final int initialBond;

  const PetType(
    this.label,
    this.emoji,
    this.initialHunger,
    this.initialJoy,
    this.initialBond,
  );
}

class PetsPage extends StatefulWidget {
  const PetsPage({super.key});

  @override
  State<PetsPage> createState() => _PetsPageState();
}

class _PetsPageState extends State<PetsPage> {
  // 当前选中的宠物类型，默认为小鸡
  PetType _selectedPet = PetType.chick;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0), // 设置背景色以匹配全局风格
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            children: [
              // 顶部导航
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "情绪萌宠 🐾",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 宠物种类选择器 (使用 Enum 遍历生成)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal, // 设置水平滑动
                physics: const BouncingScrollPhysics(), // 添加回弹效果
                child: Row(
                  children: PetType.values
                      .map(
                        (type) => Padding(
                          padding: const EdgeInsets.only(
                            right: 12,
                          ), // 给每个 Tab 增加间距
                          child: _buildPetTab(type),
                        ),
                      )
                      .toList(),
                ),
              ),

              const SizedBox(height: 20),

              // 动态显示的宠物区域
              _buildPetDisplay(_selectedPet),

              const SizedBox(height: 20),

              // 动态显示的数值条
              _buildStatBar(
                "饱腹值",
                _selectedPet.initialHunger / 100,
                "${_selectedPet.initialHunger}/100",
                Colors.orange,
              ),
              _buildStatBar(
                "快乐值",
                _selectedPet.initialJoy / 100,
                "${_selectedPet.initialJoy}/100",
                Colors.pinkAccent,
              ),
              _buildStatBar(
                "默契值",
                _selectedPet.initialBond / 100,
                "${_selectedPet.initialBond}/100",
                Colors.blue,
              ),

              const SizedBox(height: 40),
              const Text(
                "“每日早起打卡可得专属谷粒。”",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 选项卡组件：点击更新状态
  Widget _buildPetTab(PetType type) {
    bool isSelected = _selectedPet == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedPet = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 2, color: Colors.black),
          boxShadow: isSelected
              ? null
              : const [BoxShadow(offset: Offset(2, 2), color: Colors.black)],
        ),
        child: Text(
          "${type.emoji} ${type.label}",
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // 动态渲染宠物形象和按钮
  Widget _buildPetDisplay(PetType type) {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9C4),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 切换 Emoji
          Text(type.emoji, style: const TextStyle(fontSize: 100)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildActionButton("喂食"),
              const SizedBox(width: 10),
              _buildActionButton("互动"),
              const SizedBox(width: 10),
              _buildActionButton("打扮"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label) {
    return Container(
      width: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(width: 2, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(2, 2), color: Colors.black)],
      ),
      child: Center(
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatBar(String label, double val, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 2, color: Colors.black),
        ),
        child: Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: val,
                  color: color,
                  backgroundColor: Colors.grey.shade100,
                  minHeight: 10,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
