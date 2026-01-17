import 'package:flutter/material.dart';

import '../../data.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  final _contentController = TextEditingController();

  String selectedTag = "温和吐槽";
  final List<String> tags = ["温和吐槽", "疯狂输出", "破防碎碎念", "日常打卡"];

  String selectedTime = "永久";
  final List<String> timeOptions = ["永久", "3天", "7天", "1个月"];

  bool isAnonymous = true; // 新增：匿名状态
  bool _isSubmitting = false;

  DateTime? _calculateExpiry(String option) {
    final now = DateTime.now();
    switch (option) {
      case "3天":
        return now.add(const Duration(days: 3));
      case "7天":
        return now.add(const Duration(days: 7));
      case "1个月":
        return now.add(const Duration(days: 30));
      default:
        return null;
    }
  }

  Future<void> _handlePublish() async {
    final content = _contentController.text.trim();
    if (content.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final userId = supabase.auth.currentUser?.id;
      final expiry = _calculateExpiry(selectedTime);

      debugPrint("Publishing post.");

      await supabase.from('ququ_posts').insert({
        'user_id': userId,
        'content': content,
        'tag': selectedTag, //
        'expires_at': expiry?.toIso8601String(), //
        'is_anonymous': isAnonymous, //
        'like_count': 0, //
        'comment_count': 0, //
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint("Error publishing post: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("发布失败")));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _buildTopBar(context),
              const SizedBox(height: 25),
              const Text(
                "选择分类",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
              _buildTagSelector(),
              const SizedBox(height: 25),
              _buildAnonymousToggle(), // 新增开关
              const SizedBox(height: 25),
              _buildInputArea(),
              const SizedBox(height: 30),
              const Text(
                "发布存留时间",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 15),
              _buildTimeOptions(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            "取消",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        Column(
          children: [
            Text(
              "发起蛐蛐",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 4),
            Container(height: 4, width: 60, color: Color(0xFFFDE047)),
          ],
        ),
        GestureDetector(
          onTap: _handlePublish,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            decoration: BoxDecoration(
              color: _isSubmitting ? Colors.grey : Colors.black,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(3, 3),
                  color: Colors.grey.shade400,
                ),
              ],
            ),
            child: Text(
              _isSubmitting ? "..." : "发布",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnonymousToggle() {
    return GestureDetector(
      onTap: () => setState(() => isAnonymous = !isAnonymous),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  isAnonymous ? Icons.visibility_off : Icons.visibility,
                  color: Colors.black,
                ),
                const SizedBox(width: 12),
                const Text(
                  "匿名发布",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            Switch(
              value: isAnonymous,
              activeThumbColor: Colors.green,
              onChanged: (val) => setState(() => isAnonymous = val),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: tags.map((tag) {
          bool isSelected = selectedTag == tag;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => selectedTag = tag),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF3B82F6) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(width: 2, color: Colors.black),
                  boxShadow: isSelected
                      ? null
                      : [
                          const BoxShadow(
                            offset: Offset(3, 3),
                            color: Colors.black,
                          ),
                        ],
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      height: 240,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(width: 3, color: Colors.black),
      ),
      child: TextField(
        controller: _contentController,
        maxLines: null,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        decoration: const InputDecoration(
          hintText: "此刻尽情输出...",
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildTimeOptions() {
    return Wrap(
      spacing: 12,
      runSpacing: 15,
      children: timeOptions.map((time) {
        bool isSelected = selectedTime == time;
        return GestureDetector(
          onTap: () => setState(() => selectedTime = time),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(width: 2.5, color: Colors.black),
              boxShadow: isSelected
                  ? null
                  : const [
                      BoxShadow(offset: Offset(4, 4), color: Colors.black),
                    ],
            ),
            child: Text(
              time,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
