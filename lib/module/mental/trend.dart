import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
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

      // Convention: Map<String, int> where key is 'YYYY-MM-DD'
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
      final Uint8List? image = await _screenshotController.captureFromWidget(
        _buildMainCard(),
        delay: const Duration(milliseconds: 10),
      );

      if (image == null) return;

      final status = await Permission.storage.request();
      if (!status.isGranted) {
        _showSnackBar("Permission denied");
        return;
      }

      final result = await ImageGallerySaver.saveImage(
        image,
        quality: 100,
        name: "mental_trend_${DateTime.now().millisecondsSinceEpoch}",
      );

      _showSnackBar(result['isSuccess'] ? "Saved to gallery!" : "Save failed");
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
          SizedBox(
            height: 200,
            width: double.infinity,
            child: trendData.isEmpty
                ? const Center(
                    child: Text("暂无数据", style: TextStyle(color: Colors.grey)),
                  )
                : CustomPaint(
                    painter: TrendLinePainter(data: trendData, labels: days),
                  ),
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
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
    if (data.isEmpty) return;

    final paintLine = Paint()
      ..color = Colors.black
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintAxis = Paint()
      ..color = Colors.black
      ..strokeWidth = 3;

    canvas.drawLine(const Offset(0, 0), Offset(0, size.height), paintAxis);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      paintAxis,
    );

    double spacing = data.length > 1
        ? size.width / (data.length - 1)
        : size.width;
    Path path = Path();

    for (int i = 0; i < data.length; i++) {
      double x = i * spacing;
      double y = size.height - (data[i].clamp(0, 100) / 100 * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
