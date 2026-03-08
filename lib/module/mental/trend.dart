import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart' show DateFormat;

class MentalTrendPage extends StatefulWidget {
  const MentalTrendPage({super.key});

  @override
  State<MentalTrendPage> createState() => _MentalTrendPageState();
}

class _MentalTrendPageState extends State<MentalTrendPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ScreenshotController _screenshotController = ScreenshotController();

  List<double> trendData = [];
  List<String> days = [];
  bool _isLoading = true;
  int? _selectedIndex; // 当前选中的数据点索引

  @override
  void initState() {
    super.initState();
    _fetchTrendData();
  }

  Future<void> _fetchTrendData() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final response = await _supabase
          .from('profiles')
          .select('recent_crazy_stats')
          .eq('id', userId)
          .single();

      final Map<String, dynamic> statsMap =
          response['recent_crazy_stats'] ?? {};
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));

      List<String> validDates = statsMap.keys.where((dateStr) {
        try {
          DateTime dt = DateTime.parse(dateStr);
          return dt.isAfter(thirtyDaysAgo);
        } catch (e) {
          return false;
        }
      }).toList();

      validDates.sort();

      // 截取最近7天
      if (validDates.length > 7) {
        validDates = validDates.sublist(validDates.length - 7);
      }

      setState(() {
        days = validDates.map((dateStr) {
          DateTime dt = DateTime.parse(dateStr);
          return DateFormat('MM-dd').format(dt);
        }).toList();

        trendData = validDates
            .map((key) => (statsMap[key] as num).toDouble())
            .toList();

        // --- 仅供测试用的模拟数据，生产环境请删除 ---
        if (trendData.isEmpty) {
          days = ["02-06", "02-07", "02-08", "02-09", "02-10", "02-11", "今日"];
          trendData = [20.0, 45.0, 30.0, 85.0, 55.0, 92.0, 40.0];
        }
        // 默认选中最后一个点
        if (trendData.isNotEmpty) {
          _selectedIndex = trendData.length - 1;
        }

        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching trend data: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generatePoster() async {
    try {
      final Uint8List image = await _screenshotController.captureFromWidget(
        _buildMainCard(),
        delay: const Duration(milliseconds: 10),
      );
      await [Permission.photos].request();
      final result = await ImageGallerySaverPlus.saveImage(
        image,
        quality: 100,
        name: "trend_${DateTime.now().millisecondsSinceEpoch}",
      );
      _showSnackBar(result['isSuccess'] ? "已保存到相册!" : "保存失败!");
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildHeader(context),
                    const SizedBox(height: 30),
                    // 使用 Screenshot 包裹核心卡片
                    Screenshot(
                      controller: _screenshotController,
                      child: _buildMainCard(),
                    ),
                    const Spacer(),
                    // 底部操作按钮
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            "保存海报",
                            Icons.download_rounded,
                            const Color(0xFF3B82F6),
                            _generatePoster,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildActionButton(
                            "分享",
                            Icons.share_rounded,
                            Colors.black,
                            () => {},
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        const Text(
          "情绪趋势",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 40),
      ],
    );
  }

  Widget _buildMainCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "Recent Segments",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          // 动态显示选中数值
          Text(
            _selectedIndex != null && _selectedIndex! < trendData.length
                ? "${trendData[_selectedIndex!].toInt()}%"
                : "Select",
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _selectedIndex != null && _selectedIndex! < days.length
                ? days[_selectedIndex!]
                : "Date",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 30),

          // --- 核心绘制区域 ---
          LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                // 拖拽和点击都能触发数据点切换
                onPanUpdate: (details) => _handleChartTouch(
                  details.localPosition,
                  constraints.biggest,
                ),
                onTapDown: (details) => _handleChartTouch(
                  details.localPosition,
                  constraints.biggest,
                ),
                child: Container(
                  height: 220, // 增加高度给 Tooltip 留空间
                  width: double.infinity,
                  color: Colors.transparent, // 确保手势区域覆盖全图
                  child: CustomPaint(
                    painter: SmoothWaveWithGridPainter(
                      data: trendData,
                      labels: days,
                      selectedIndex: _selectedIndex,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _handleChartTouch(Offset localPosition, Size size) {
    if (trendData.isEmpty) return;

    // 这里的 padding 需要和 Painter 里的 paddingLeft/Right 保持一致
    const double paddingLeft = 0.0;
    const double paddingRight = 0.0;
    final double chartWidth = size.width - paddingLeft - paddingRight;

    // 计算每个点的间距
    double spacing = chartWidth / (trendData.length - 1);

    // 计算点击位置对应的索引
    int index = ((localPosition.dx - paddingLeft) / spacing).round();

    // 限制索引范围
    if (index < 0) index = 0;
    if (index >= trendData.length) index = trendData.length - 1;

    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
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
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 核心 Painter：结合波浪曲线 + 网格 + 交互气泡
class SmoothWaveWithGridPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  final int? selectedIndex;

  SmoothWaveWithGridPainter({
    required this.data,
    required this.labels,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    // 布局参数
    const double paddingTop = 40.0; // 留给 Tooltip 气泡
    const double paddingBottom = 30.0; // 留给 X轴日期
    final double height = size.height - paddingTop - paddingBottom;
    final double width = size.width;
    final double widthStep = width / (data.length - 1);

    // 坐标转换函数
    double getY(double val) => paddingTop + height - (val / 100 * height);
    double getX(int index) => index * widthStep;

    // 1. 绘制网格 (横纵坐标格)
    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final dashPaint = Paint()
      ..color = Colors.grey.shade100
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // 横向网格 (0, 25, 50, 75, 100)
    for (int i = 0; i <= 4; i++) {
      double y = getY(i * 25.0);
      // 画线
      canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);
      // 画 Y轴文字 (左侧)
      _drawText(
        canvas,
        "${i * 25}",
        Offset(-25, y - 6),
        color: Colors.grey.shade400,
        alignRight: true,
      );
    }

    // 纵向网格 (对应每个数据点)
    for (int i = 0; i < data.length; i++) {
      double x = getX(i);
      canvas.drawLine(
        Offset(x, paddingTop),
        Offset(x, paddingTop + height),
        dashPaint,
      );

      // 画 X轴日期
      bool isSelected = i == selectedIndex;
      _drawText(
        canvas,
        labels[i],
        Offset(x - 15, paddingTop + height + 10),
        color: isSelected ? Colors.black : Colors.grey.shade400,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        width: 30, // 限制宽度居中
      );
    }

    // 2. 绘制波浪曲线 (Smooth Wave)
    final path = Path();
    path.moveTo(0, getY(data[0]));

    for (int i = 0; i < data.length - 1; i++) {
      final x1 = getX(i);
      final y1 = getY(data[i]);
      final x2 = getX(i + 1);
      final y2 = getY(data[i + 1]);

      final controlX1 = x1 + widthStep / 2;
      final controlY1 = y1;
      final controlX2 = x1 + widthStep / 2;
      final controlY2 = y2;

      path.cubicTo(controlX1, controlY1, controlX2, controlY2, x2, y2);
    }

    // 3. 渐变填充
    final fillPath = Path.from(path);
    fillPath.lineTo(width, paddingTop + height);
    fillPath.lineTo(0, paddingTop + height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF3B82F6).withValues(alpha: 0.3),
          const Color(0xFF3B82F6).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, paddingTop, width, height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 4. 描边
    final strokePaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);

    // 5. 绘制交互点与 Tooltip (点击显示数据)
    if (selectedIndex != null && selectedIndex! < data.length) {
      final cx = getX(selectedIndex!);
      final cy = getY(data[selectedIndex!]);

      // 外圈光晕
      canvas.drawCircle(
        Offset(cx, cy),
        12,
        Paint()..color = const Color(0xFF3B82F6).withValues(alpha: 0.2),
      );
      // 白底
      canvas.drawCircle(Offset(cx, cy), 6, Paint()..color = Colors.white);
      // 蓝芯
      canvas.drawCircle(
        Offset(cx, cy),
        4,
        Paint()..color = const Color(0xFF3B82F6),
      );

      // --- Tooltip 气泡 ---
      final String text = "${data[selectedIndex!].toInt()}";
      final textSpan = TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      final bubbleWidth = textPainter.width + 16;
      final bubbleHeight = textPainter.height + 12;
      final bubbleRect = Rect.fromCenter(
        center: Offset(cx, cy - 25),
        width: bubbleWidth,
        height: bubbleHeight,
      );

      // 气泡背景
      final bubblePaint = Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(bubbleRect, const Radius.circular(8)),
        bubblePaint,
      );

      // 小三角
      final trianglePath = Path()
        ..moveTo(cx - 5, cy - 25 + bubbleHeight / 2)
        ..lineTo(cx + 5, cy - 25 + bubbleHeight / 2)
        ..lineTo(cx, cy - 10) // 指向点
        ..close();
      canvas.drawPath(trianglePath, bubblePaint);

      // 气泡文字
      textPainter.paint(
        canvas,
        Offset(bubbleRect.left + 8, bubbleRect.top + 6),
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    Color color = Colors.grey,
    FontWeight fontWeight = FontWeight.normal,
    bool alignRight = false,
    double? width,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: fontWeight),
      ),
      textDirection: TextDirection.ltr,
      textAlign: width != null ? TextAlign.center : TextAlign.left,
    );

    if (width != null) {
      textPainter.layout(minWidth: width, maxWidth: width);
    } else {
      textPainter.layout();
    }

    if (alignRight) {
      textPainter.paint(
        canvas,
        Offset(offset.dx - textPainter.width, offset.dy),
      );
    } else {
      textPainter.paint(canvas, offset);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
