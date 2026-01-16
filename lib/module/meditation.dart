import 'package:flutter/material.dart';
import 'dart:async';

class MeditationPage extends StatefulWidget {
  const MeditationPage({super.key});

  @override
  State<MeditationPage> createState() => _MeditationPageState();
}

class _MeditationPageState extends State<MeditationPage>
    with TickerProviderStateMixin {
  // 核心状态
  int _selectedMinutes = 5;
  int _remainingSeconds = 300;
  bool _isActive = false;
  Timer? _timer;

  // 新增：背景音状态
  String _selectedSound = "雨声";
  final List<Map<String, String>> _sounds = [
    {"name": "雨声", "emoji": "🌧️"},
    {"name": "海浪", "emoji": "🌊"},
    {"name": "森林", "emoji": "🌲"},
    {"name": "静音", "emoji": "🔇"},
  ];

  late AnimationController _breathingController;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  void _toggleTimer() {
    setState(() {
      if (_isActive) {
        _timer?.cancel();
        _isActive = false;
      } else {
        _isActive = true;
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            if (_remainingSeconds > 0) {
              _remainingSeconds--;
            } else {
              _timer?.cancel();
              _isActive = false;
            }
          });
        });
      }
    });
  }

  void _setDuration(int mins) {
    if (_isActive) return;
    setState(() {
      _selectedMinutes = mins;
      _remainingSeconds = mins * 60;
    });
  }

  String _formatTime() {
    int m = _remainingSeconds ~/ 60;
    int s = _remainingSeconds % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F7FF),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    _buildTimerCircle(),
                    const SizedBox(height: 40),
                    _buildSectionHeader("设置冥想时长", "$_selectedMinutes 分钟"),
                    _buildDurationSelector(),
                    _buildSlider(),
                    const SizedBox(height: 30),
                    _buildSectionHeader("背景音选择", _selectedSound),
                    _buildSoundSelector(), // 修改后的背景音选择器
                    const SizedBox(height: 40),
                    _buildActionBtn(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 中心计时器大圆圈：图标随背景音切换
  Widget _buildTimerCircle() {
    // 根据选中的背景音获取对应的 Emoji
    String currentEmoji = _sounds.firstWhere(
      (s) => s['name'] == _selectedSound,
    )['emoji']!;

    return ScaleTransition(
      scale: _isActive
          ? Tween(begin: 1.0, end: 1.08).animate(_breathingController)
          : const AlwaysStoppedAnimation(1.0),
      child: Container(
        width: 260,
        height: 260,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(width: 4, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(10, 10), color: Colors.black),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(currentEmoji, style: const TextStyle(fontSize: 70)),
            Text(
              _formatTime(),
              style: const TextStyle(
                fontSize: 54,
                fontWeight: FontWeight.w900,
                letterSpacing: -2,
              ),
            ),
            Text(
              _isActive ? "呼~ 吸~" : "准备好了吗？",
              style: const TextStyle(
                color: Color(0xFF60A5FA),
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 核心修改：可点击的背景音选择器 ---
  Widget _buildSoundSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: _sounds.map((sound) {
        bool isSelected = _selectedSound == sound['name'];
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedSound = sound['name']!;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF60A5FA) : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  width: 2.5,
                  color: isSelected
                      ? Colors.black
                      : Colors.black.withValues(alpha: 0.5),
                ),
                boxShadow: isSelected
                    ? [
                        const BoxShadow(
                          offset: Offset(3, 3),
                          color: Colors.black,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(sound['emoji']!, style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 4),
                  Text(
                    sound['name']!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 快捷时长选择
  Widget _buildDurationSelector() {
    final times = [1, 3, 5, 10];
    return Row(
      children: times.map((m) {
        bool isSelected = _selectedMinutes == m;
        return Expanded(
          child: GestureDetector(
            onTap: () => _setDuration(m),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(width: 2.5, color: Colors.black),
                boxShadow: isSelected
                    ? null
                    : const [
                        BoxShadow(offset: Offset(2, 2), color: Colors.black),
                      ],
              ),
              alignment: Alignment.center,
              child: Text(
                "${m}m",
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 开始/停止引导按钮
  Widget _buildActionBtn() {
    return GestureDetector(
      onTap: _toggleTimer,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 75,
        decoration: BoxDecoration(
          color: _isActive ? const Color(0xFFEF4444) : const Color(0xFF3B82F6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 3.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(0, 6), color: Colors.black),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isActive ? Icons.stop_circle : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 32,
            ),
            const SizedBox(width: 10),
            Text(
              _isActive ? "停止引导" : "开始引导",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 辅助：AppBar
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(width: 2.5, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(2, 2), color: Colors.black),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 20),
            ),
          ),
          const SizedBox(width: 20),
          const Text(
            "放松冥想 🧘‍♂️",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
          Text(
            val,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider() {
    return SliderTheme(
      data: SliderThemeData(
        activeTrackColor: Colors.black,
        inactiveTrackColor: Colors.white,
        thumbColor: Colors.black,
        trackHeight: 6,
      ),
      child: Slider(
        value: _selectedMinutes.toDouble(),
        min: 1,
        max: 30,
        onChanged: _isActive ? null : (v) => _setDuration(v.toInt()),
      ),
    );
  }
}
