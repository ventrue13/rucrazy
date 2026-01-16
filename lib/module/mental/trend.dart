import 'package:flutter/material.dart';

class MentalTrendPage extends StatefulWidget {
  const MentalTrendPage({super.key});

  @override
  State<MentalTrendPage> createState() => _MentalTrendPageState();
}

class _MentalTrendPageState extends State<MentalTrendPage> {
  // 预设的最近7天精神状态数值 (0-100)
  final List<double> trendData = [20, 45, 10, 85, 40, 60, 95];
  final List<String> days = ["D1", "D2", "D3", "D4", "D5", "D6", "D7"];

  // 模拟生成海报
  void _generatePoster() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("正在生成海报并保存到相册..."),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // 1. 顶部标题栏
              Row(
                children: [
                  _buildBackButton(context),
                  const SizedBox(width: 15),
                  const Text(
                    "发疯趋势 📈",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              // 2. 趋势图大卡片
              _buildMainCard(),
              const SizedBox(height: 30),
              // 3. 底部操作按钮
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      "生成海报",
                      Icons.image_outlined,
                      const Color(0xFF60A5FA),
                      _generatePoster,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildActionButton(
                      "导出链接",
                      Icons.share_outlined,
                      const Color(0xFF4ADE80),
                      () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("功能正在开发中...")),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(width: 3.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "过去7天精神状态波动图",
            style: TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 30),
          // 折线图绘制区域
          SizedBox(
            height: 200,
            width: double.infinity,
            child: CustomPaint(
              painter: TrendLinePainter(data: trendData, labels: days),
            ),
          ),
          const SizedBox(height: 40),
          // 下方文字装饰
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
            ),
            child: const Text(
              "“ 这条不规则的曲线，是你在这个内卷世界里，努力维持自我的最佳证明。 ”",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                height: 1.5,
                color: Color(0xFF4B5563),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 2.5, color: Colors.black),
        ),
        child: const Icon(Icons.arrow_back_ios_new, size: 18),
      ),
    );
  }
}

class TrendLinePainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  TrendLinePainter({required this.data, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Colors.black
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintAxis = Paint()
      ..color = Colors.black
      ..strokeWidth = 3;

    // 1. 绘制坐标轴
    canvas.drawLine(Offset(0, 0), Offset(0, size.height), paintAxis); // Y轴
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      paintAxis,
    ); // X轴

    double spacing = size.width / (data.length - 1);
    Path path = Path();

    for (int i = 0; i < data.length; i++) {
      // 将 0-100 的数值映射到坐标高度
      double x = i * spacing;
      double y = size.height - (data[i] / 100 * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      // 绘制数据点标签 (D1, D2...)
      _drawText(canvas, labels[i], Offset(x - 10, size.height + 10));
    }

    canvas.drawPath(path, paintLine);
  }

  void _drawText(Canvas canvas, String text, Offset offset) {
    TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
