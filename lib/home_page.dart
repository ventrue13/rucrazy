import 'package:flutter/material.dart';
import 'config.dart';

class HomePage extends StatelessWidget {
  final Function(int)? onNavigate;
  const HomePage({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        // Added to prevent overflow
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "CRAZY HUB V1.0",
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "今天，您疯了么? 🤪",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(width: 2),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.bolt, color: Colors.orange),
                      Text(
                        " 250",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildStatusCard(),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.3,
              children: [
                _buildMenuCard(
                  title: "蛐蛐一下",
                  sub: "TREE HOLE",
                  bgColor: const Color(0xFFE6F4FF),
                  textColor: const Color(0xFF60A5FA),
                  icon: Icons.chat_bubble_outline,
                  iconColor: Colors.blue,
                  onTap: () => onNavigate?.call(PageIndex.treeHole.index),
                ),
                _buildMenuCard(
                  title: "受气包",
                  sub: "RELEASE",
                  bgColor: const Color(0xFFFFF1F0),
                  textColor: const Color(0xFFF87171),
                  icon: Icons.delete_outline,
                  iconColor: Colors.red,
                  onTap: () => onNavigate?.call(PageIndex.healingAngry.index),
                ),
                _buildMenuCard(
                  title: "电子宠物",
                  sub: "PETS",
                  bgColor: const Color(0xFFF6FFED),
                  textColor: const Color(0xFF4ADE80),
                  icon: Icons.pets_outlined,
                  iconColor: Colors.green,
                  onTap: () => onNavigate?.call(PageIndex.healingPets.index),
                ),
                _buildMenuCard(
                  title: "疯值测评",
                  sub: "TESTING",
                  bgColor: const Color(0xFFF9F0FF),
                  textColor: const Color(0xFFC084FC),
                  icon: Icons.military_tech_outlined,
                  iconColor: Colors.purple,
                  onTap: () => onNavigate?.call(PageIndex.healingMad.index),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildFortuneCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(width: 2),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("精神状态报告", style: TextStyle(color: Colors.grey)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  "疯值偏高",
                  style: TextStyle(color: Colors.orange, fontSize: 10),
                ),
              ),
            ],
          ),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "68%",
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
              Text(
                " / 可控发疯",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: 0.68,
            backgroundColor: Colors.grey.shade200,
            color: Colors.black,
            minHeight: 12,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget _buildFortuneCard() {
    return GestureDetector(
      onTap: () => onNavigate?.call(PageIndex.fortune.index), // 修改：点击跳转到算卦页
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFDEB71),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: const Row(
          children: [
            Text("🔮", style: TextStyle(fontSize: 30)),
            SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "今日运势",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
                Text(
                  "点击测测摸鱼成功率",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Spacer(),
            Icon(Icons.chevron_right, color: Colors.black),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String sub,
    required Color bgColor,
    required Color textColor,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: iconColor, size: 28),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900, // font-black
                    fontSize: 18,
                    color: Colors.black,
                  ),
                ),
                Text(
                  sub,
                  style: TextStyle(
                    color: textColor, // 匹配 text-blue-400 等
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
