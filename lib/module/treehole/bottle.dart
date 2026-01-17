import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../data.dart';

/// 漂流瓶交互状态枚举
enum BottleInteraction {
  idle, // 初始状态/主界面
  fishing, // 正在打捞
  caught, // 捞到了瓶子（待打开）
  reading, // 正在阅读捡到的瓶子
  writing, // 正在写新瓶子
}

class BottlePage extends StatefulWidget {
  const BottlePage({super.key});

  @override
  State<BottlePage> createState() => _BottlePageState();
}

class _BottlePageState extends State<BottlePage> {
  final _contentController = TextEditingController();

  // 1. 使用 Enum 管理状态
  BottleInteraction _currentStatus = BottleInteraction.idle;
  bool isHistoryView = false;

  Map<String, dynamic>? currentBottle; // 当前捞到的瓶子内容
  List<Map<String, dynamic>> myPublishedBottles = [];
  List<Map<String, dynamic>> myPickedBottles = [];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  /// 获取历史记录 [cite: 33, 34]
  Future<void> _fetchHistory() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      // 查询我发布的瓶子 [cite: 34]
      final published = await supabase
          .from('drift_bottles')
          .select()
          .eq('sender_id', userId)
          .order('created_at', ascending: false);

      // 查询我捡到的瓶子 [cite: 34]
      final picked = await supabase
          .from('drift_bottles')
          .select()
          .eq('picked_by', userId)
          .order('picked_at', ascending: false);

      if (mounted) {
        setState(() {
          myPublishedBottles = List<Map<String, dynamic>>.from(published);
          myPickedBottles = List<Map<String, dynamic>>.from(picked);
        });
      }
    } catch (e) {
      debugPrint("获取历史失败: $e");
    }
  }

  /// 打捞逻辑：更新数据库状态 [cite: 34]
  void _handleFish() async {
    setState(() => _currentStatus = BottleInteraction.fishing);
    final userId = supabase.auth.currentUser?.id;

    try {
      await Future.delayed(const Duration(milliseconds: 1800));

      // 寻找状态为 floating 的瓶子 [cite: 34]
      final response = await supabase
          .from('drift_bottles')
          .select()
          .eq('status', 'floating')
          .neq('sender_id', userId as Object)
          .limit(15);

      final List bottles = response;
      if (bottles.isNotEmpty) {
        final selected = bottles[math.Random().nextInt(bottles.length)];

        // 更新为已捡起状态 [cite: 34]
        await supabase
            .from('drift_bottles')
            .update({
              'status': 'picked',
              'picked_by': userId,
              'picked_at': DateTime.now().toIso8601String(),
            })
            .eq('id', selected['id']);

        setState(() {
          currentBottle = selected;
          _currentStatus = BottleInteraction.caught;
        });
      } else {
        setState(() => _currentStatus = BottleInteraction.idle);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("海上风平浪静，没有捞到瓶子...")));
        }
      }
    } catch (e) {
      setState(() => _currentStatus = BottleInteraction.idle);
    }
  }

  /// 投掷逻辑：插入新记录 [cite: 34]
  void _handleThrow() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;
    final userId = supabase.auth.currentUser?.id;

    try {
      await supabase.from('drift_bottles').insert({
        'sender_id': userId,
        'content': content,
        'status': 'floating', // 初始状态为漂流中 [cite: 34]
      });

      _contentController.clear();
      setState(() => _currentStatus = BottleInteraction.idle);
      _fetchHistory();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("瓶子带着你的秘密飘走了...")));
      }
    } catch (e) {
      debugPrint("扔瓶子失败: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: Stack(
        children: [
          _buildOceanBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: isHistoryView
                      ? _buildHistorySection()
                      : _buildMainInteraction(),
                ),
              ],
            ),
          ),
          // 悬浮层切换
          if (_currentStatus == BottleInteraction.writing)
            _buildWritingOverlay(),
          if (_currentStatus == BottleInteraction.reading)
            _buildReadingOverlay(),
        ],
      ),
    );
  }

  // --- UI 构建方法 ---

  Widget _buildOceanBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE0F2FE), Color(0xFFF0F9FF), Color(0xFFFDFDF0)],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildCircularBtn(
            Icons.arrow_back_ios_new,
            () => Navigator.pop(context),
          ),
          Text(
            isHistoryView ? "航海日志" : "精神漂流瓶",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          _buildCircularBtn(
            isHistoryView ? Icons.waves : Icons.history_edu_rounded,
            () => setState(() {
              isHistoryView = !isHistoryView;
              _currentStatus = BottleInteraction.idle; // 切换视图时重置状态
            }),
            bgColor: Colors.black,
            iconColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildMainInteraction() {
    switch (_currentStatus) {
      case BottleInteraction.fishing:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.black, strokeWidth: 6),
              SizedBox(height: 25),
              Text(
                "正在努力打捞...",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ],
          ),
        );
      case BottleInteraction.caught:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "🌊 惊喜发现！",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: () =>
                    setState(() => _currentStatus = BottleInteraction.reading),
                child: _buildNeumorphicBottle(),
              ),
              const SizedBox(height: 40),
              _buildActionBtn(
                "拆开看看",
                () =>
                    setState(() => _currentStatus = BottleInteraction.reading),
                isPrimary: true,
              ),
            ],
          ),
        );
      default:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildActionBtn("打捞瓶子", _handleFish, isPrimary: true),
              const SizedBox(height: 25),
              _buildActionBtn(
                "写个瓶子",
                () =>
                    setState(() => _currentStatus = BottleInteraction.writing),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildWritingOverlay() {
    return _buildBlurOverlay(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        padding: const EdgeInsets.all(25),
        decoration: _cardDecoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "把烦恼封进瓶子",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _contentController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "这一刻的心情是...",
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: _buildActionBtn(
                    "放弃",
                    () =>
                        setState(() => _currentStatus = BottleInteraction.idle),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildActionBtn("投掷", _handleThrow, isPrimary: true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingOverlay() {
    return _buildBlurOverlay(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        padding: const EdgeInsets.all(30),
        decoration: _cardDecoration().copyWith(color: const Color(0xFFFEFCE8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "来自深海的消息",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              currentBottle?['content'] ?? "",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 35),
            _buildActionBtn(
              "让它继续漂流",
              () => setState(() => _currentStatus = BottleInteraction.idle),
              isPrimary: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.black,
            indicatorWeight: 4,
            tabs: [
              Tab(text: "捡到的"),
              Tab(text: "扔出的"),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildBottleList(myPickedBottles),
                _buildBottleList(myPublishedBottles),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottleList(List<Map<String, dynamic>> bottles) {
    if (bottles.isEmpty) return const Center(child: Text("你的日志空空如也..."));
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: bottles.length,
      itemBuilder: (context, index) {
        final b = bottles[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(width: 2.5, color: Colors.black),
            boxShadow: const [
              BoxShadow(offset: Offset(4, 4), color: Colors.black),
            ],
          ),
          child: Text(
            b['content'],
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }

  // --- 样式封装 ---

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(35),
    border: Border.all(width: 4, color: Colors.black),
    boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
  );

  Widget _buildBlurOverlay({required Widget child}) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black.withValues(alpha: 0.4),
      child: Center(child: child),
    );
  }

  Widget _buildActionBtn(
    String label,
    VoidCallback onTap, {
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
        decoration: BoxDecoration(
          color: isPrimary ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: isPrimary
              ? null
              : [const BoxShadow(offset: Offset(4, 4), color: Colors.black)],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isPrimary ? Colors.white : Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildCircularBtn(
    IconData icon,
    VoidCallback onTap, {
    Color bgColor = Colors.white,
    Color iconColor = Colors.black,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: Border.all(width: 3, color: Colors.black),
        ),
        child: Icon(icon, size: 24, color: iconColor),
      ),
    );
  }

  Widget _buildNeumorphicBottle() {
    return Container(
      width: 140,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(45),
        border: Border.all(width: 4, color: Colors.black),
        boxShadow: const [
          BoxShadow(offset: Offset(6, 6), color: Colors.blueAccent),
        ],
      ),
      child: const Center(child: Text("🍾", style: TextStyle(fontSize: 80))),
    );
  }
}
