import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  final VoidCallback onBack;
  const ProfilePage({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 背景色采用全站统一的米黄色
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    // 1. 头像区域
                    _buildAvatarSection(),
                    const SizedBox(height: 25),

                    // 2. 昵称与标签
                    const Text(
                      "赛博发疯家 #9527",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildBadge("精神领袖", const Color(0xFFFDE047)),
                        const SizedBox(width: 12),
                        _buildBadge("摸鱼专家", const Color(0xFF93C5FD)),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // 3. 数据统计方块 (疯点/蛐蛐/收藏)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatBox("250", "疯点"),
                        _buildStatBox("12", "蛐蛐"),
                        _buildStatBox("2", "海藏"),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // 4. 历史记录列表
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "历史记录",
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildListTile(
                      Icons.workspace_premium,
                      "精神测评结论",
                      "2023-12-15 获得“疯顶”",
                      const Color(0xFFF3E8FF),
                    ),
                    const SizedBox(height: 20),
                    _buildListTile(
                      Icons.history,
                      "漂流瓶收集历史",
                      "已收集 52 个历史回响",
                      const Color(0xFFE0F2FE),
                    ),
                    const SizedBox(height: 20),
                    _buildListTile(
                      Icons.settings_outlined,
                      "偏好设置",
                      "",
                      const Color(0xFFF0FDF4),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 自定义 AppBar
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSquareBtn(Icons.arrow_back_ios_new, () => onBack()),
          const Text(
            "疯友档案",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          _buildSquareBtn(
            Icons.logout,
            () {},
            bgColor: const Color(0xFFF87171),
          ), // 退出按钮红色
        ],
      ),
    );
  }

  // 头像区域 (还原图片中的叠层效果)
  Widget _buildAvatarSection() {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(width: 4, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
      ),
      child: const Center(
        child: Text("🧔", style: TextStyle(fontSize: 70)), // 模拟 Emoji 头像
      ),
    );
  }

  // 标签组件
  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 2.5, color: Colors.black),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
      ),
    );
  }

  // 数据统计方块
  Widget _buildStatBox(String value, String label) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(width: 3, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // 底部列表项
  Widget _buildListTile(
    IconData icon,
    String title,
    String subtitle,
    Color iconBg,
  ) {
    return GestureDetector(
      onTap: () {}, // 留空实现
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(width: 2, color: Colors.black),
              ),
              child: Icon(icon, size: 22, color: Colors.black),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // 基础方块按钮
  Widget _buildSquareBtn(
    IconData icon,
    VoidCallback onTap, {
    Color bgColor = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 2.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(2, 2), color: Colors.black),
          ],
        ),
        child: Icon(
          icon,
          size: 22,
          color: bgColor == Colors.white ? Colors.black : Colors.white,
        ),
      ),
    );
  }
}
