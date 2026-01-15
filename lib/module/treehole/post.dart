import 'package:flutter/material.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  // 当前选中的存留时间
  String selectedTime = "永久";
  final List<String> timeOptions = ["永久", "3天", "7天", "1个月", "自定义"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0), // 统一的背景米黄色
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              // 1. 顶部操作栏
              _buildTopBar(context),
              const SizedBox(height: 30),
              // 2. 输入框区域
              _buildInputArea(),
              const SizedBox(height: 40),
              // 3. 发布存留时间标题
              const Text(
                "发布存留时间",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              // 4. 选项按钮列表
              _buildTimeOptions(),
            ],
          ),
        ),
      ),
    );
  }

  // 顶部导航栏：取消、标题、发布按钮
  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            "取消",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        Column(
          children: [
            Text(
              "发起蛐蛐",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 4),
            // 标题下方的黄色装饰条
            Container(height: 4, width: 60, color: Color(0xFFFDE047)),
          ],
        ),
        GestureDetector(
          onTap: () {
            // 执行发布逻辑
            Navigator.pop(context);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(offset: Offset(3, 3), color: Colors.grey),
              ],
            ),
            child: const Text(
              "发布",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 大文本输入区域
  Widget _buildInputArea() {
    return Container(
      height: 300,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(width: 3.5, color: Colors.black),
      ),
      child: const TextField(
        maxLines: null,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: "吐槽工作？吐槽生活？此刻尽情输出...",
          hintStyle: TextStyle(color: Colors.grey),
          border: InputBorder.none,
        ),
      ),
    );
  }

  // 存留时间选项按钮组
  Widget _buildTimeOptions() {
    return Wrap(
      spacing: 12, // 水平间距
      runSpacing: 15, // 垂直间距
      children: timeOptions.map((time) {
        bool isSelected = selectedTime == time;
        return GestureDetector(
          onTap: () => setState(() => selectedTime = time),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(width: 2.5, color: Colors.black),
              boxShadow: isSelected
                  ? null
                  : const [
                      BoxShadow(offset: Offset(4, 4), color: Colors.black),
                    ],
            ),
            child: Text(
              time,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
