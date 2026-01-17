import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final _supabase = Supabase.instance.client;
  List<int> _giftDays = []; // 存储有奖品的日期（几号）
  bool _isLoading = true;
  String _latestRewardName = "暂无勋章";

  @override
  void initState() {
    super.initState();
    _fetchRewardHistory();
  }

  Future<void> _fetchRewardHistory() async {
    final userId = _supabase.auth.currentUser?.id;
    final now = DateTime.now();
    // 获取本月第一天
    final startOfMonth = DateTime(now.year, now.month, 1).toIso8601String();

    try {
      // 查询本月所有记录，并关联奖品名称
      final data = await _supabase
          .from('user_rewards_log')
          .select('created_at, blind_box_rewards(name)')
          .eq('user_id', userId!)
          .gte('created_at', startOfMonth);

      final List logs = data as List;
      Set<int> days = {};
      String latestName = "点击盲盒开启惊喜";

      for (var log in logs) {
        final date = DateTime.parse(log['created_at']);
        days.add(date.day);
        // 简单逻辑：取最后一条记录作为底部显示的勋章
        latestName = log['blind_box_rewards']['name'] ?? latestName;
      }

      setState(() {
        _giftDays = days.toList();
        _latestRewardName = latestName;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("获取历史记录失败: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const SizedBox(height: 10),
                  _buildAppBar(context),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildCalendarCard(),
                  ),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildDashedQuoteCard(),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCalendarCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(width: 3, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
      ),
      child: Column(
        children: [
          Text(
            "${DateTime.now().month}月状态记录",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: 31,
            itemBuilder: (context, index) {
              int day = index + 1;
              bool hasGift = _giftDays.contains(day);
              return _buildDayCell(day, hasGift);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(int day, bool hasGift) {
    return Container(
      decoration: BoxDecoration(
        color: hasGift ? const Color(0xFFFDE047) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: 1.5,
          color: hasGift ? Colors.black : Colors.grey.shade200,
        ),
      ),
      child: Center(
        child: Text(
          hasGift ? "🎁" : "$day",
          style: TextStyle(
            fontSize: hasGift ? 14 : 12,
            fontWeight: FontWeight.bold,
            color: hasGift ? Colors.black : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }

  Widget _buildDashedQuoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Text(
        "“ 最近获得：$_latestRewardName ”",
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFFA855F7),
          fontSize: 14,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            "精神日历",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
