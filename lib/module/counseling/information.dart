import 'package:flutter/material.dart';

import 'data.dart';

class InformationPage extends StatelessWidget {
  final Counselor info;

  const InformationPage({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0), // 统一米黄色背景
      body: SafeArea(
        child: Column(
          children: [
            // 1. 顶部自定义导航
            _buildAppBar(context),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // 2. 专家核心信息卡片
                    _buildExpertHeaderCard(info),
                    const SizedBox(height: 40),
                    // 3. 专家介绍标题
                    _buildSectionHeader("专家介绍"),
                    const SizedBox(height: 15),
                    // 4. 介绍内容正文
                    Text(
                      info.intro,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF4B5563),
                        height: 1.8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 200), // 为底部悬浮按钮留出空间
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // 5. 底部悬浮操作区域
      bottomSheet: _buildBottomActionArea(),
    );
  }

  // 顶部导航栏
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _buildSquareBtn(
            Icons.arrow_back_ios_new,
            () => Navigator.pop(context),
          ),
          const SizedBox(width: 20),
          const Text(
            "专家详情",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // 核心信息卡片 (带硬阴影)
  Widget _buildExpertHeaderCard(Counselor info) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(width: 3.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
      ),
      child: Column(
        children: [
          // 头像
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(width: 2.5, color: Colors.black),
              boxShadow: const [
                BoxShadow(offset: Offset(4, 4), color: Colors.black),
              ],
            ),
            child: const Icon(Icons.person, size: 80, color: Color(0xFF3B82F6)),
          ),
          const SizedBox(height: 20),
          // 姓名与头衔
          Text(
            info.name,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            info.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3B82F6),
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(height: 30),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 25),
          // 三项统计数据
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem("案例", "1.2k+"),
              _buildStatItem("评分", "5.0"),
              _buildStatItem("从业", "12y"),
            ],
          ),
        ],
      ),
    );
  }

  // 统计单项
  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  // 带有装饰条的标题
  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(width: 6, height: 24, color: Colors.black),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  // 底部动作区域
  Widget _buildBottomActionArea() {
    return Container(
      color: const Color(0xFFFDFDF0),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 预约联系按钮
          _buildLargeButton(
            Icons.chat_bubble_outline,
            "预约联系",
            Colors.black,
            Colors.white,
          ),
          const SizedBox(height: 15),
          // 单次咨询价格条
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(width: 2.5, color: Colors.black),
              boxShadow: const [
                BoxShadow(offset: Offset(4, 4), color: Colors.black),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "单次咨询 (60min)",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
                const Text(
                  "¥ 299.00",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: Color(0xFFF97316),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 辅助组件：方块按钮
  Widget _buildSquareBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 2.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(2, 2), color: Colors.black),
          ],
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }

  // 辅助组件：大型按钮
  Widget _buildLargeButton(
    IconData icon,
    String label,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.grey)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
