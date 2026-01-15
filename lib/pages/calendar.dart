import 'package:flutter/material.dart';

class RewardCalendarPage extends StatelessWidget {
  const RewardCalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 模拟有奖励的日期索引（0-30对应1-31号）
    final List<int> giftDays = [3, 8, 15, 22];

    return Scaffold(
      // 背景采用浅紫色，呼应日历主题色
      backgroundColor: const Color(0xFFF5F3FF),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildAppBar(context),
            const SizedBox(height: 30),

            // 1. 主日历卡片
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildCalendarCard(giftDays),
            ),

            const SizedBox(height: 40),

            // 2. 底部虚线装饰条
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildDashedQuoteCard(),
            ),
          ],
        ),
      ),
    );
  }

  // 顶部导航栏
  Widget _buildAppBar(BuildContext context) {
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
                "收集日历 🗓️",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
              // 标题下方的紫色装饰条
              Container(height: 5, width: 80, color: Color(0xFFA78BFA)),
            ],
          ),
        ],
      ),
    );
  }

  // 主日历卡片布局
  Widget _buildCalendarCard(List<int> giftDays) {
    final List<String> weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(width: 3.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
      ),
      child: Column(
        children: [
          // 星期表头
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekDays
                .map(
                  (d) => Text(
                    d,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          // 日期网格
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 15,
              crossAxisSpacing: 10,
            ),
            itemCount: 31,
            itemBuilder: (context, index) {
              bool isGiftDay = giftDays.contains(index);
              return _buildDateItem(index + 1, isGiftDay);
            },
          ),
        ],
      ),
    );
  }

  // 单个日期格子
  Widget _buildDateItem(int day, bool isGift) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isGift ? const Color(0xFFFDE047) : Colors.white, // 有礼包为黄色
        shape: BoxShape.circle,
        border: Border.all(
          width: 1.5,
          color: isGift ? Colors.black : Colors.grey.shade300,
        ),
      ),
      child: isGift
          ? const Text("🎁", style: TextStyle(fontSize: 14))
          : Text(
              "$day",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade400,
              ),
            ),
    );
  }

  // 底部虚线名言卡片
  Widget _buildDashedQuoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: const Text(
        "“ 获得‘精神状态领先全球’虚拟勋章一枚 ”",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Color(0xFFA855F7), // 紫色字体
          fontSize: 14,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
        ),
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
