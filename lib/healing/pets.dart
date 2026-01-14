import 'package:flutter/material.dart';

class HealingPetsPage extends StatelessWidget {
  final Function(int)? onNavigate;
  const HealingPetsPage({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        // Added scrolling capability
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => onNavigate?.call(0),
                  child: const Icon(Icons.chevron_left, size: 30),
                ),
                const SizedBox(width: 10),
                const Text(
                  "情绪萌宠 🐾",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPetTab("🐣 发疯小鸡", true),
                _buildPetTab("🐼 摆烂熊猫", false),
                _buildPetTab("🐘 emo小象", false),
              ],
            ),
            const SizedBox(height: 20),
            _buildPetDisplay(),
            const SizedBox(height: 20),
            _buildStatBar("饱腹值", 0.8, "80/100", Colors.orange),
            _buildStatBar("快乐值", 0.45, "45/100", Colors.pinkAccent),
            _buildStatBar("默契值", 0.2, "20/100", Colors.blue),
            const SizedBox(height: 40),
            const Text(
              "“每日早起打卡可得专属谷粒。”",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildPetTab(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPetDisplay() {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9C4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(width: 2),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("🐥", style: TextStyle(fontSize: 100)),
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
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 1.5),
      ),
      child: Center(
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatBar(String label, double val, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 1.5),
        ),
        child: Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 10),
            Expanded(
              child: LinearProgressIndicator(
                value: val,
                color: color,
                backgroundColor: Colors.grey.shade100,
                minHeight: 8,
                borderRadius: BorderRadius.circular(5),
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
