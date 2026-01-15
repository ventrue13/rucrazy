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
class CrazyCheckInSheet extends StatelessWidget {
  const CrazyCheckInSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final options = [
      {'val': 10, 'label': '没疯', 'desc': '“ 内心如止水 ”'},
      {'val': 55, 'label': '快疯了', 'desc': '“ 在边缘反复试探 ”'},
      {'val': 95, 'label': '疯了', 'desc': '“ 灵魂已升天 ”'},
    ];

    return Container(
      padding: const EdgeInsets.all(30),
      decoration: const BoxDecoration(
        color: Color(0xFFFDFCF0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(width: 3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "目测目前的精神状态：",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...options.map((opt) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: GestureDetector(
                // 返回选中的值和对应的默认文案
                onTap: () => Navigator.pop(context, {
                  'val': opt['val'],
                  'text': (opt['label'] as String),
                }),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(width: 2.5),
                    boxShadow: const [
                      BoxShadow(offset: Offset(4, 4), color: Colors.black),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        opt['label'] as String,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        opt['desc'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade400,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
          const SizedBox(height: 20),
        ],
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
