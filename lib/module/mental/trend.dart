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
  int? _selectedIndex; // Track the tapped point for interaction

  @override
  void initState() {
    super.initState();
    _fetchTrendData();
  }

  /// Fetches and filters the recent_crazy_stats Map from Supabase
  Future<void> _fetchTrendData() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final response = await _supabase
          .from('profiles')
          .select('recent_crazy_stats')
          .eq('id', userId)
          .single();

      // Convention: Map<String, int> where key is 'YYYY-MM-DD' [cite: 11]
      final Map<String, dynamic> statsMap =
          response['recent_crazy_stats'] ?? {};

      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));

      // 1. Filter for records in the past 30 days
      List<String> validDates = statsMap.keys.where((dateStr) {
        try {
          DateTime dt = DateTime.parse(dateStr);
          return dt.isAfter(thirtyDaysAgo);
        } catch (e) {
          return false;
        }
      }).toList();

      // 2. Sort chronologically
      validDates.sort();

      // 3. Take only the latest 7 records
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
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching trend data: $e");
      setState(() => _isLoading = false);
    }
  }

  /// Saves the chart as an image to Mobile Gallery
  Future<void> _generatePoster() async {
    try {
      final Uint8List image = await _screenshotController.captureFromWidget(
        _buildMainCard(),
        delay: const Duration(milliseconds: 10),
      );

      void requestPermission() async {
        Map<Permission, PermissionStatus> statuses = await [
          Permission.photos,
        ].request();
        debugPrint("Permission statuses: $statuses");
      }

      requestPermission();

      final result = await ImageGallerySaverPlus.saveImage(
        image,
        quality: 100,
        name: "mental_trend_${DateTime.now().millisecondsSinceEpoch}",
      );

      _showSnackBar(result['isSuccess'] ? "已保存到相册!" : "保存失败!");
    } catch (e) {
      debugPrint("Error generating poster: $e");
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
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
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
                    _buildMainCard(),
                    const SizedBox(height: 30),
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
                            () =>
                                _showSnackBar("Function under development..."),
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
          // Added LayoutBuilder and GestureDetector for interactive chart
          LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (details) =>
                    _handleChartTap(details.localPosition, constraints.biggest),
                child: SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: trendData.isEmpty
                      ? const Center(
                          child: Text(
                            "暂无数据",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : CustomPaint(
                          painter: TrendLinePainter(
                            data: trendData,
                            labels: days,
                            selectedIndex: _selectedIndex,
                          ),
                        ),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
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

  /// Calculates which data point was tapped
  void _handleChartTap(Offset localPosition, Size size) {
    if (trendData.isEmpty) return;

    const double paddingLeft = 40.0;
    const double paddingRight = 10.0;
    final double chartWidth = size.width - paddingLeft - paddingRight;

    double spacing = trendData.length > 1
        ? chartWidth / (trendData.length - 1)
        : chartWidth;

    // Find the closest point index based on X coordinate
    int index = ((localPosition.dx - paddingLeft) / spacing).round();

    if (index >= 0 && index < trendData.length) {
      setState(() {
        _selectedIndex = index;
      });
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
  final int? selectedIndex;

  TrendLinePainter({
    required this.data,
    required this.labels,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const double paddingRight = 10.0;
    const double paddingLeft = 40.0; // Space for Y-axis labels
    const double paddingTop = 30.0; // Space for tooltip
    const double paddingBottom = 20.0;

    final double chartWidth = size.width - paddingLeft - paddingRight;
    final double chartHeight = size.height - paddingTop - paddingBottom;

    // 1. Draw Grid Lines and Y-axis Labels
    final gridPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final List<int> yLevels = [0, 25, 50, 75, 100];
    for (var level in yLevels) {
      double y = paddingTop + chartHeight - (level / 100 * chartHeight);

      canvas.drawLine(
        Offset(paddingLeft, y),
        Offset(paddingLeft + chartWidth, y),
        gridPaint,
      );

      _drawText(
        canvas,
        "$level%",
        Offset(5, y - 7),
        color: Colors.black45,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      );
    }

    // 2. Prepare Points
    double spacing = data.length > 1
        ? chartWidth / (data.length - 1)
        : chartWidth;

    List<Offset> points = [];
    for (int i = 0; i < data.length; i++) {
      double x = paddingLeft + (i * spacing);
      double y =
          paddingTop +
          chartHeight -
          (data[i].clamp(0, 100) / 100 * chartHeight);
      points.add(Offset(x, y));
    }

    // 3. Draw Area Gradient
    Path areaPath = Path();
    areaPath.moveTo(points.first.dx, paddingTop + chartHeight);
    for (var p in points) {
      areaPath.lineTo(p.dx, p.dy);
    }
    areaPath.lineTo(points.last.dx, paddingTop + chartHeight);
    areaPath.close();

    final areaGradient =
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF60A5FA).withValues(alpha: 0.3),
            Colors.white.withValues(alpha: 0.01),
          ],
        ).createShader(
          Rect.fromLTWH(paddingLeft, paddingTop, chartWidth, chartHeight),
        );

    canvas.drawPath(areaPath, Paint()..shader = areaGradient);

    // 4. Draw Main Line
    final linePaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Path linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    // 5. Draw Points, Tooltips, and X-axis Labels
    for (int i = 0; i < points.length; i++) {
      final bool isSelected = i == selectedIndex;

      final pointPaint = Paint()
        ..color = isSelected ? const Color(0xFFF87171) : Colors.black
        ..style = PaintingStyle.fill;

      final pointStroke = Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      // Draw point
      canvas.drawCircle(points[i], isSelected ? 6 : 4, pointPaint);
      canvas.drawCircle(points[i], isSelected ? 6 : 4, pointStroke);

      // Draw Tooltip if selected
      if (isSelected) {
        _drawTooltip(canvas, points[i], data[i].toInt().toString());
      }

      // Draw X-axis label
      _drawText(
        canvas,
        labels[i],
        Offset(points[i].dx - 12, paddingTop + chartHeight + 8),
        color: isSelected ? Colors.black : Colors.black54,
        fontSize: 10,
        fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
      );
    }

    // 6. Draw Axes
    final axisPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(paddingLeft, paddingTop),
      Offset(paddingLeft, paddingTop + chartHeight),
      axisPaint,
    );
    canvas.drawLine(
      Offset(paddingLeft, paddingTop + chartHeight),
      Offset(paddingLeft + chartWidth, paddingTop + chartHeight),
      axisPaint,
    );
  }

  void _drawTooltip(Canvas canvas, Offset point, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: "$text%",
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final double rectWidth = textPainter.width + 12;
    final double rectHeight = textPainter.height + 8;
    final Rect rect = Rect.fromCenter(
      center: Offset(point.dx, point.dy - 22),
      width: rectWidth,
      height: rectHeight,
    );

    final RRect rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    final bubblePaint = Paint()..color = Colors.black;

    canvas.drawRRect(rrect, bubblePaint);

    final path = Path()
      ..moveTo(point.dx - 5, point.dy - 14)
      ..lineTo(point.dx + 5, point.dy - 14)
      ..lineTo(point.dx, point.dy - 8)
      ..close();
    canvas.drawPath(path, bubblePaint);

    textPainter.paint(canvas, Offset(rect.left + 6, rect.top + 4));
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    Color color = Colors.grey,
    double fontSize = 10,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant TrendLinePainter oldDelegate) =>
      oldDelegate.data != data ||
      oldDelegate.labels != labels ||
      oldDelegate.selectedIndex != selectedIndex;
}
