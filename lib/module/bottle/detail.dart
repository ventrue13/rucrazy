import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import '../../widgets/crazy_ui.dart';

class BottleDetailPage extends StatelessWidget {
  final Map<String, dynamic> bottle;
  final bool isMine; // true if I sent it, false if I picked it

  const BottleDetailPage({
    super.key,
    required this.bottle,
    this.isMine = false,
  });

  // Re-implementing the rot logic to keep this page standalone
  String _applyRotText(String text, int ageInDays) {
    // If it's my bottle, I can always read it clearly (no rot)
    if (isMine) return text;

    if (ageInDays <= 0) return text;

    // Rot probability increases with age, max 80%
    double rotProbability = (ageInDays * 0.05).clamp(0.0, 0.8);
    math.Random random = math.Random(
      text.hashCode,
    ); // Use hashcode for consistent rot pattern

    return text
        .split('')
        .map((char) {
          const punctuation = ' ，。？！\n';
          return (!punctuation.contains(char) &&
                  random.nextDouble() < rotProbability)
              ? '□'
              : char;
        })
        .join('');
  }

  @override
  Widget build(BuildContext context) {
    // Calculate dates
    final createdAt = DateTime.parse(bottle['created_at']).toLocal();
    final pickedAt = bottle['picked_at'] != null
        ? DateTime.parse(bottle['picked_at']).toLocal()
        : null;

    // Calculate age for rot effect (based on picked time)
    final age = pickedAt != null
        ? DateTime.now().difference(pickedAt).inDays
        : 0;

    final content = bottle['content'] ?? "";
    final displayContent = _applyRotText(content, age);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Center(
          child: CrazyIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: () => Navigator.pop(context),
            size: 18,
          ),
        ),
        title: Text(
          isMine ? "我的漂流瓶" : "捕获的漂流瓶",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: CrazyCard(
                  color: const Color(0xFFF9FAFB),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Info
                      Row(
                        children: [
                          Icon(
                            isMine ? Icons.outbound : Icons.inbox,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('yyyy-MM-dd HH:mm').format(
                              isMine ? createdAt : (pickedAt ?? DateTime.now()),
                            ),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFEEEEEE),
                        ),
                      ),

                      // Main Content
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Text(
                            "“ $displayContent ”",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              height: 1.6,
                              fontStyle: FontStyle.italic,
                              color: Color(0xFF333333),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Footer / Status
                      if (!isMine && age > 30)
                        CrazyBadge(
                          label: "字迹由于存放过长已模糊",
                          color: Colors.orange,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CrazyButton(
                onTap: () => Navigator.pop(context),
                color: Colors.black,
                padding: 16,
                child: const Center(
                  child: Text(
                    "收起信纸",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
