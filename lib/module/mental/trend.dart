import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:permission_handler/permission_handler.dart';
import 'package:screenshot/screenshot.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 情绪趋势页面：展示用户疯值的历史变化曲线及打卡日历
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

  /// 当前选中的数据点索引
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _fetchTrendData();
  }

  /// 获取趋势数据
  Future<void> _fetchTrendData() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      // TODO: 建议移至 MentalService
      final checkInData = await _supabase
          .from('check_ins')
          .select('check_in_date, crazy_value')
          .eq('user_id', userId)
          .order('check_in_date', ascending: true);

      final List<Map<String, dynamic>> statsList =
          List<Map<String, dynamic>>.from(checkInData);

      setState(() {
        days = statsList.map((item) {
          DateTime dt = DateTime.parse(item['check_in_date']);
          return DateFormat('MM-dd').format(dt);
        }).toList();

        trendData = statsList
            .map((item) => (item['crazy_value'] as num).toDouble())
            .toList();

        // 如果数据不足，保留模拟逻辑进行展示
        if (trendData.isEmpty) {
          days = ["02-06", "02-07", "02-08", "02-09", "02-10", "02-11", "今日"];
          trendData = [20.0, 45.0, 30.0, 85.0, 55.0, 92.0, 40.0];
        }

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

  /// 生成并保存分享海报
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _isLoading
                ? const SizedBox(
                    height: 500,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildHeader(context),
                      const SizedBox(height: 30),
                      Screenshot(
                        controller: _screenshotController,
                        child: _buildMainCard(),
                      ),
                      const SizedBox(height: 30),
                      _buildMentalCalendar(),
                      const SizedBox(height: 30),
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
      ),
    );
  }

  // --- UI 构建方法 ---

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

  /// 构建主趋势卡片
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
            "疯值曲线",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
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
          LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onPanUpdate: (details) => _handleChartTouch(
                  details.localPosition,
                  constraints.biggest,
                ),
                onTapDown: (details) => _handleChartTouch(
                  details.localPosition,
                  constraints.biggest,
                ),
                child: Container(
                  height: 220,
                  width: double.infinity,
                  color: Colors.transparent,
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

  /// 构建精神状态日历
  Widget _buildMentalCalendar() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabase
          .from('check_ins')
          .stream(primaryKey: ['id'])
          .eq('user_id', _supabase.auth.currentUser?.id ?? '')
          .order('check_in_date', ascending: true),
      builder: (context, snapshot) {
        final checkIns = snapshot.data ?? [];
        final Map<int, Map<String, dynamic>> checkInMap = {};
        final now = DateTime.now();

        for (var ci in checkIns) {
          try {
            final date = DateTime.parse(ci['check_in_date']);
            if (date.year == now.year && date.month == now.month) {
              checkInMap[date.day] = ci;
            }
          } catch (_) {}
        }

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "精神状态日历",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    DateFormat('yyyy年MM月').format(now),
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: DateTime(now.year, now.month + 1, 0).day,
                itemBuilder: (context, index) {
                  final day = index + 1;
                  final checkIn = checkInMap[day];
                  final hasData = checkIn != null;
                  final value = hasData
                      ? (checkIn['crazy_value'] as int? ?? 50)
                      : 0;

                  Color color = Colors.white;
                  if (hasData) {
                    color = getCrazyColor(value).withValues(alpha: 0.2);
                  }

                  return Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: hasData
                            ? getCrazyColor(value).withValues(alpha: 0.5)
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "$day",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: hasData
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: hasData ? Colors.black87 : Colors.black26,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// 获取疯值对应的颜色
  Color getCrazyColor(int value) {
    if (value >= 80) return Colors.redAccent;
    if (value >= 50) return Colors.orangeAccent;
    if (value >= 30) return Colors.blueAccent;
    return Colors.greenAccent;
  }

  /// 处理图表触摸/滑动手势
  void _handleChartTouch(Offset localPosition, Size size) {
    if (trendData.isEmpty) return;
    const double paddingLeft = 0.0;
    const double paddingRight = 0.0;
    final double chartWidth = size.width - paddingLeft - paddingRight;
    double spacing = chartWidth / (trendData.length - 1);
    int index = ((localPosition.dx - paddingLeft) / spacing).round();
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

/// 趋势图绘制器：绘制平滑曲线、网格、标签和选中提示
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
    const double paddingTop = 40.0;
    const double paddingBottom = 30.0;
    final double height = size.height - paddingTop - paddingBottom;
    final double width = size.width;
    final double widthStep = width / (data.length - 1);

    double getY(double val) => paddingTop + height - (val / 100 * height);
    double getX(int index) => index * widthStep;

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final dashPaint = Paint()
      ..color = Colors.grey.shade100
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // 绘制水平网格线及刻度
    for (int i = 0; i <= 4; i++) {
      double y = getY(i * 25.0);
      canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);
      _drawText(
        canvas,
        "${i * 25}",
        Offset(-25, y - 6),
        color: Colors.grey.shade400,
        alignRight: true,
      );
    }

    // 绘制垂直刻度线及日期标签
    for (int i = 0; i < data.length; i++) {
      double x = getX(i);
      canvas.drawLine(
        Offset(x, paddingTop),
        Offset(x, paddingTop + height),
        dashPaint,
      );
      bool isSelected = i == selectedIndex;
      _drawText(
        canvas,
        labels[i],
        Offset(x - 15, paddingTop + height + 10),
        color: isSelected ? Colors.black : Colors.grey.shade400,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        width: 30,
      );
    }

    // 绘制平滑曲线路径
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

    // 绘制渐变填充区域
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

    // 绘制曲线轮廓
    final strokePaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, strokePaint);

    // 绘制选中点提示
    final int? sIdx = selectedIndex;
    if (sIdx != null && sIdx < data.length) {
      final cx = getX(sIdx);
      final cy = getY(data[sIdx]);
      canvas.drawCircle(
        Offset(cx, cy),
        12,
        Paint()..color = const Color(0xFF3B82F6).withValues(alpha: 0.2),
      );
      canvas.drawCircle(Offset(cx, cy), 6, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(cx, cy),
        4,
        Paint()..color = const Color(0xFF3B82F6),
      );

      final textSpan = TextSpan(
        text: "${data[sIdx].toInt()}",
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
      final bubblePaint = Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(bubbleRect, const Radius.circular(8)),
        bubblePaint,
      );
      final trianglePath = Path()
        ..moveTo(cx - 5, cy - 25 + bubbleHeight / 2)
        ..lineTo(cx + 5, cy - 25 + bubbleHeight / 2)
        ..lineTo(cx, cy - 10)
        ..close();
      canvas.drawPath(trianglePath, bubblePaint);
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

