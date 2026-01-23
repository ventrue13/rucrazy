import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';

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
      backgroundColor: const Color(0xFFFDFCF0), // Paper background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isMine ? "我的漂流瓶" : "捕获的漂流瓶",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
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
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF8E8), // Inner paper color
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(width: 4, color: Colors.black),
                    boxShadow: const [
                      BoxShadow(offset: Offset(8, 8), color: Colors.black),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Info
                      Row(
                        children: [
                          Icon(
                            isMine ? Icons.outbound : Icons.inbox,
                            size: 20,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('yyyy-MM-dd HH:mm').format(
                              isMine ? createdAt : (pickedAt ?? DateTime.now()),
                            ),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const Divider(
                        height: 30,
                        thickness: 2,
                        color: Colors.black12,
                      ),

                      // Main Content
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Text(
                            "“ $displayContent ”",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              height: 1.8,
                              fontStyle: FontStyle.italic,
                              color: Color(0xFF333333),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Footer / Status
                      if (!isMine && age > 30)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.red,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  "由于存放时间过长，部分字迹已模糊不清...",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Bottom Action Button (Optional, e.g., Delete or Share)
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 40,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    "收起信纸",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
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
