import 'package:flutter/material.dart';

class FortunePage extends StatefulWidget {
  final Function()? onBack;
  const FortunePage({super.key, required this.onBack});

  @override
  State<FortunePage> createState() => _FortunePageState();
}

// 1. 添加 SingleTickerProviderStateMixin
class _FortunePageState extends State<FortunePage>
    with SingleTickerProviderStateMixin {
  bool _isResultRevealed = false;
  bool _isShaking = false;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    // 2. 初始化动画控制器：持续时间短，往返执行
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  // 3. 执行摇晃动画的逻辑
  void _startShaking() async {
    setState(() => _isShaking = true);

    // 重复上下/左右小范围抖动 5 次
    for (int i = 0; i < 5; i++) {
      await _shakeController.forward();
      await _shakeController.reverse();
    }

    if (mounted) {
      setState(() {
        _isShaking = false;
        _isResultRevealed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9EC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              // ... 顶部导航栏代码保持不变 ...
              Row(
                children: [
                  GestureDetector(
                    onTap: () => widget.onBack?.call(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(width: 2, color: Colors.black),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        size: 28,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  const Text(
                    "今日运势 🔮",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),

              // 4. 使用 AnimatedBuilder 包裹图标实现位移动画
              AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  // 计算偏移量：控制器值 * 抖动幅度
                  double offset = _shakeController.value * 10.0;
                  return Transform.translate(
                    offset: Offset(offset, 0), // 左右抖动
                    child: child,
                  );
                },
                child: const Center(
                  child: Text("🏺", style: TextStyle(fontSize: 120)),
                ),
              ),

              const SizedBox(height: 40),

              _isResultRevealed ? _buildResultView() : _buildInitialView(),

              const Spacer(),
              // ... 免责声明代码保持不变 ...
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Text(
                  "*本算卦仅供娱乐，若结果不准，那一定是卦的问题",
                  style: TextStyle(
                    color: Color(0xFFAAAAAA),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitialView() {
    return GestureDetector(
      onTap: _isShaking ? null : _startShaking, // 5. 抖动时禁用点击
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: _isShaking ? Colors.grey : const Color(0xFFFBA15F),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2.5, color: Colors.black),
          boxShadow: _isShaking
              ? null
              : const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
        ),
        alignment: Alignment.center,
        child: Text(
          _isShaking ? "正在算卦..." : "点击摇一摇",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  // _buildResultView 保持不变
  Widget _buildResultView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(6, 6), color: Colors.black)],
      ),
      child: Column(
        children: [
          const Text(
            "大吉 · 摸鱼成真",
            style: TextStyle(
              color: Color(0xFFE67E22),
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "今日适合在工位进行深度发呆，领导路过也不会发现。",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF333333),
              fontWeight: FontWeight.bold,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 30),
          GestureDetector(
            onTap: () => setState(() => _isResultRevealed = false),
            child: Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(width: 2, color: Colors.black),
                ),
              ),
              child: const Text(
                "再求一卦",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
