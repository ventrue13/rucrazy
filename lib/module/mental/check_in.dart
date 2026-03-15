import 'package:flutter/material.dart';
import '../../services/auth.dart';
import '../../widgets/crazy_ui.dart';
import 'check.dart';

/// 首页打卡模块
class CheckInModule extends StatefulWidget {
  final VoidCallback onCheckInSuccess;
  const CheckInModule({super.key, required this.onCheckInSuccess});

  @override
  State<CheckInModule> createState() => CheckInModuleState();
}

class CheckInModuleState extends State<CheckInModule> {
  final List<String> _tags = ["蜂了", "没蜂", "已蜂勿扰", "待蜂"];
  String? _selectedTag;
  final TextEditingController _reasonController = TextEditingController();
  bool _hasCheckedInToday = false;
  Map<String, dynamic>? _todayCheckIn;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkTodayStatus();
  }

  Future<void> _checkTodayStatus() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final today = DateTime.now().toIso8601String().split('T')[0];
    final data = await supabase
        .from('check_ins')
        .select()
        .eq('user_id', userId)
        .eq('check_in_date', today)
        .maybeSingle();

    if (mounted) {
      setState(() {
        _hasCheckedInToday = data != null;
        _todayCheckIn = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _submitCheckIn() async {
    if (_selectedTag == null) return;

    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final crazyValue = _selectedTag == "蜂了"
          ? 90
          : (_selectedTag == "没蜂" ? 10 : 50);

      await supabase.from('check_ins').insert({
        'user_id': userId,
        'tag': _selectedTag,
        'reason': _reasonController.text,
        'crazy_value': crazyValue,
      });

      if (mounted) {
        setState(() {
          _hasCheckedInToday = true;
        });
        widget.onCheckInSuccess();
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Check-in failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("打卡失败: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasCheckedInToday) {
      return _buildCheckedInCard();
    }

    return _buildCheckInPrompt();
  }

  Widget _buildCheckInPrompt() {
    return CrazyCard(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF1C1C1E),
      onTap: () => showCheckInDialog(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "今天，您蜂了么？",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "点击此处快速打卡",
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.amber,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckedInCard() {
    final tag = _todayCheckIn?['tag'] ?? "已打卡";
    final value = _todayCheckIn?['crazy_value'] ?? 0;

    return CrazyCard(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF1C1C1E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "今日状态",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              CrazyBadge(label: tag, color: getCrazyColor(value as int)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _todayCheckIn?['reason']?.isNotEmpty == true
                ? "原因：${_todayCheckIn!['reason']}"
                : "今天还没写发疯理由...",
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  void showCheckInDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 30,
            top: 20,
            left: 20,
            right: 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "今天，您蜂了么？",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                children: _tags
                    .map(
                      (tag) => ChoiceChip(
                        label: Text(tag),
                        selected: _selectedTag == tag,
                        onSelected: (selected) =>
                            setModalState(() => _selectedTag = tag),
                        selectedColor: Colors.amber,
                        backgroundColor: Colors.grey.shade100,
                        labelStyle: TextStyle(
                          color: _selectedTag == tag
                              ? Colors.black
                              : Colors.grey.shade600,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _reasonController,
                decoration: InputDecoration(
                  hintText: "输入发疯/没疯的原因...",
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedTag != null ? _submitCheckIn : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "确认打卡",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
