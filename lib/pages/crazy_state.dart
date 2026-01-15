import 'package:flutter/material.dart';

// --- 核心工具函数 ---

// 根据数值获取颜色
Color getCrazyColor(int value) {
  if (value < 30) return const Color(0xFF4ADE80); // Green
  if (value < 60) return const Color(0xFFFACC15); // Yellow
  if (value < 90) return const Color(0xFFFB923C); // Orange
  return const Color(0xFFEF4444); // Red
}

// 根据数值获取文案 (新增，确保逻辑统一)
String getCrazyText(int value) {
  if (value < 30) return "没疯，甚至有点无聊";
  if (value < 60) return "疯到一半卡住了";
  if (value < 90) return "表面没疯内心已炸";
  return "疯顶：精神状态领先全球";
}

// --- 组件部分 ---

// 1. 目测状态弹窗 (Bottom Sheet)
class CrazyCheckInPage extends StatelessWidget {
  const CrazyCheckInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final options = [
      {'val': 10, 'label': '没疯', 'desc': '“ 内心如止水 ”'},
      {'val': 55, 'label': '快疯了', 'desc': '“ 在边缘反复试探 ”'},
      {'val': 95, 'label': '疯了', 'desc': '“ 灵魂已升天 ”'},
    ];

    return Scaffold(
      // 背景色改为图片中的米黄色/淡绿色
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // 1. 自定义返回按钮
              _buildBackButton(context),
              const SizedBox(height: 40),
              // 2. 标题
              const Text(
                "目测目前的精神/状态：",
                style: TextStyle(
                  fontSize: 28, // 调大字号
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 40),
              // 3. 选项列表
              Expanded(
                child: ListView(
                  children: options
                      .map((opt) => _buildOptionCard(context, opt))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
      // 这里的 BottomNavigationBar 需要你根据项目已有的进行配置
    );
  }

  // 构建类似图片中的大圆角黑色阴影卡片
  Widget _buildOptionCard(BuildContext context, Map<String, dynamic> opt) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: GestureDetector(
        onTap: () =>
            Navigator.pop(context, {'val': opt['val'], 'text': opt['label']}),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40), // 极大的圆角
            border: Border.all(width: 4, color: Colors.black), // 粗边框
            boxShadow: const [
              BoxShadow(
                offset: Offset(8, 8), // 明显的黑色硬阴影
                color: Colors.black,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                opt['label'] as String,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                opt['desc'] as String,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 自定义返回按钮样式
  Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(width: 2, color: Colors.black),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new,
          size: 20,
          color: Colors.black,
        ),
      ),
    );
  }
}

// 2. 专业测评询问弹窗 (Dialog)
class ProAssessmentDialog extends StatelessWidget {
  const ProAssessmentDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(width: 3),
          boxShadow: const [
            BoxShadow(offset: Offset(8, 8), color: Colors.black),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "初步判断已保存!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.orange,
                fontStyle: FontStyle.italic,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "要进行更精准的专业深度测评吗？",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),
            // 开启测评按钮
            GestureDetector(
              onTap: () => Navigator.pop(context, true), // 返回 true 代表去测评
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE047), // Yellow
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(width: 2.5),
                  boxShadow: const [
                    BoxShadow(offset: Offset(0, 3), color: Colors.black),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  "开启专业测评",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            const SizedBox(height: 15),
            // 直接查看按钮
            GestureDetector(
              onTap: () => Navigator.pop(context, false), // 返回 false 代表不去
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(width: 2.5),
                ),
                alignment: Alignment.center,
                child: const Text(
                  "直接查看结果",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 3. 最终结果弹窗 (Dialog)
class CrazyResultDialog extends StatelessWidget {
  final int finalValue;
  const CrazyResultDialog({super.key, required this.finalValue});

  @override
  Widget build(BuildContext context) {
    // 使用统一的逻辑获取标题
    final String title = getCrazyText(finalValue);
    final Color color = getCrazyColor(finalValue);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(width: 3),
          boxShadow: const [
            BoxShadow(offset: Offset(8, 8), color: Colors.black),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "“ $title ”",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.orange,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(width: 3),
                boxShadow: const [
                  BoxShadow(offset: Offset(2, 2), color: Colors.black),
                ],
              ),
              child: Text(
                "疯值: $finalValue%",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 30),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE047),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(width: 2.5),
                ),
                alignment: Alignment.center,
                child: const Text(
                  "朕知道了",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
