import 'package:flutter/material.dart';
import 'quiz.dart';

// --- Core Utility Functions ---

/// Returns the theme color based on the mental state value.
Color getCrazyColor(int value) {
  if (value < 30) return const Color(0xFF4ADE80); // Green
  if (value < 60) return const Color(0xFFFACC15); // Yellow
  if (value < 90) return const Color(0xFFFB923C); // Orange
  return const Color(0xFFEF4444); // Red
}

/// Returns the status text based on the mental state value (Unified logic).
String getCrazyText(int value) {
  if (value < 30) return "没疯，甚至有点无聊";
  if (value < 60) return "疯到一半卡住了";
  if (value < 90) return "表面没疯内心已炸";
  return "疯顶：精神状态领先全球";
}

// --- Components ---

/// 1. Preliminary Assessment Page (Scaffold-based as provided)
class MentalCheckPage extends StatelessWidget {
  const MentalCheckPage({super.key});

  @override
  Widget build(BuildContext context) {
    final options = [
      {'val': 10, 'label': '没疯', 'desc': '“ 内心如止水 ”'},
      {'val': 55, 'label': '快疯了', 'desc': '“ 在边缘反复试探 ”'},
      {'val': 95, 'label': '疯了', 'desc': '“ 灵魂已升天 ”'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // 1. Custom Back Button
              _buildBackButton(context),
              const SizedBox(height: 40),
              // 2. Title
              const Text(
                "目测目前的精神/状态：",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 40),
              // 3. Option List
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
    );
  }

  /// Builds a card with large rounded corners and a hard black shadow.
  Widget _buildOptionCard(BuildContext context, Map<String, dynamic> opt) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: GestureDetector(
        onTap: () async {
          // Show the professional assessment dialog directly on this screen
          final bool? wantProTest = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (context) => const ProAssessmentDialog(),
          );

          if (context.mounted) {
            // Return to Home with the preliminary value and the choice for pro assessment
            Navigator.pop(context, {
              'val': opt['val'],
              'wantProTest': wantProTest ?? false,
            });
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(width: 4, color: Colors.black),
            boxShadow: const [
              BoxShadow(offset: Offset(8, 8), color: Colors.black),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                opt['label'] as String,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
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

  /// Custom back button style.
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

/// 2. Professional Assessment Inquiry Dialog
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
          border: Border.all(width: 3, color: Colors.black),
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
                fontWeight: FontWeight.w600,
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
            // Start Professional Assessment Button
            GestureDetector(
              onTap: () =>
                  Navigator.pop(context, true), // Return true to start test
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE047), // Yellow
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(width: 2.5, color: Colors.black),
                  boxShadow: const [
                    BoxShadow(offset: Offset(0, 3), color: Colors.black),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  "开启专业测评",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 15),
            // Direct View Result Button
            GestureDetector(
              onTap: () =>
                  Navigator.pop(context, false), // Return false to skip
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(width: 2.5, color: Colors.black),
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

/// 3. Final Result Dialog
class CrazyResultDialog extends StatelessWidget {
  final int finalValue;
  const CrazyResultDialog({super.key, required this.finalValue});

  @override
  Widget build(BuildContext context) {
    final String title = getCrazyText(finalValue);
    final Color color = getCrazyColor(finalValue);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(width: 3, color: Colors.black),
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
                fontWeight: FontWeight.w600,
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
                border: Border.all(width: 3, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(2, 2), color: Colors.black),
                ],
              ),
              child: Text(
                "疯值: $finalValue%",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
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
                  border: Border.all(width: 2.5, color: Colors.black),
                ),
                alignment: Alignment.center,
                child: const Text(
                  "朕知道了",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AssessmentPage extends StatelessWidget {
  const AssessmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F0), // 匹配图片中的米黄色背景
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 2),
              color: Colors.white,
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Row(
          children: [
            Text(
              '疯值测评 📊',
              style: TextStyle(
                color: Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '趣味测评实验室',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 20),
            // 精神内耗等级测试
            _buildAssessmentCard(
              context: context,
              icon: '🤯',
              title: '精神内耗等级测试',
              questionCount: 3,
              description: '点亮星级回答',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        QuizPage(quizType: QuizType.mentalFatigue),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // 摸鱼适配度评估
            _buildAssessmentCard(
              context: context,
              icon: '🐟',
              title: '摸鱼适配度评估',
              questionCount: 3,
              description: '点亮星级回答',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        QuizPage(quizType: QuizType.fishAdaptability),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 构建测评卡片
  Widget _buildAssessmentCard({
    required BuildContext context,
    required String icon,
    required String title,
    required int questionCount,
    required String description,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black, width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(0, 4), // 底部阴影
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // 左侧图标容器
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(icon, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(width: 16),
            // 中间文字信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '共 $questionCount 题',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 右侧箭头
            Icon(
              Icons.arrow_forward_ios,
              size: 20,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
