import 'package:flutter/material.dart';

class VentPage extends StatefulWidget {
  final VoidCallback? onBack;
  const VentPage({super.key, this.onBack});

  @override
  State<VentPage> createState() => _VentPageState();
}

class _VentPageState extends State<VentPage> {
  // 状态控制：0 为选择对象页面，1 为文字输入发泄页面
  int step = 0;
  String selectedTarget = "";

  final List<String> targets = ['甩锅同事', '画饼领导', '严苛导师', '催婚亲戚'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: step == 0 ? _buildTargetSelection() : _buildInputVent(),
        ),
      ),
    );
  }

  // 在 _VentPageState 类定义中添加
  final TextEditingController _customTargetController = TextEditingController();

  @override
  void dispose() {
    _customTargetController.dispose();
    super.dispose();
  }

  // 第一阶段：选择对象 (对应左图)
  Widget _buildTargetSelection() {
    return Scrollbar(
      thickness: 8, // 加粗滚动条
      radius: const Radius.circular(10),
      child: SingleChildScrollView(
        // 增加物理滚动反馈，使其在滑动时更有质感
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildBackBtn(() => widget.onBack?.call()),
            const SizedBox(height: 40),
            // 标题带红底色装饰
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "受气包专区 🥊",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Container(
                  height: 8,
                  width: 160,
                  color: Colors.red.withOpacity(0.8),
                ),
              ],
            ),
            const SizedBox(height: 40),
            // 九宫格按钮 - 保持 GridView 但需要设置 shrinkWrap 和禁止内部滚动
            GridView.builder(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(), // 由外部 SingleChildScrollView 统一滚动
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 1.3,
              ),
              itemCount: targets.length,
              itemBuilder: (context, index) {
                return _buildTargetCard(targets[index]);
              },
            ),
            const SizedBox(height: 20),
            // 自定义对象按钮 (虚线边框效果)
            _buildCustomInputCard(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  // 新增：自定义输入卡片组件
  Widget _buildCustomInputCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        // 使用灰色边框模拟虚线感
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
          style: BorderStyle.solid,
        ),
        color: Colors.grey.shade50,
      ),
      child: Row(
        children: [
          const Text(
            "+ ",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: TextField(
              controller: _customTargetController,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              decoration: const InputDecoration(
                hintText: "自定义发泄对象...",
                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                border: InputBorder.none,
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  setState(() {
                    selectedTarget = value;
                    step = 1; // 进入发泄输入页
                  });
                }
              },
            ),
          ),
          // 点击确认按钮
          IconButton(
            icon: const Icon(Icons.check_circle, color: Colors.black),
            onPressed: () {
              if (_customTargetController.text.trim().isNotEmpty) {
                setState(() {
                  selectedTarget = _customTargetController.text;
                  step = 1;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  // 第二阶段：输入发泄 (对应右图)
  Widget _buildInputVent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: _buildBackBtn(() => setState(() => step = 0)),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 虚线边框大输入框
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F0), // 浅红色背景
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      width: 3,
                      color: Colors.black,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: const TextField(
                    maxLines: null,
                    autofocus: true,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFCA5A5),
                    ),
                    decoration: InputDecoration(
                      hintText: "在这里疯狂发泄，输入的一切都将化为粉末，无人知晓...",
                      hintStyle: TextStyle(color: Color(0xFFFECACA)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                // 顶部绝对保密标签
                Positioned(
                  top: -15,
                  left: 30,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(offset: Offset(2, 2), color: Colors.red),
                      ],
                    ),
                    child: const Text(
                      "绝对保密模式已开启",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          // 彻底粉碎按钮
          GestureDetector(
            onTap: () => _handleCrush(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(35),
                boxShadow: const [
                  BoxShadow(offset: Offset(0, 6), color: Colors.red),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                "彻底粉碎情绪 💥",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // 辅助：打击对象卡片
  Widget _buildTargetCard(String label) {
    return GestureDetector(
      onTap: () => setState(() {
        selectedTarget = label;
        step = 1;
      }),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F0),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(width: 3, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(6, 6), color: Color(0xFFEF4444)),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // 辅助：返回按钮
  Widget _buildBackBtn(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 2, color: Colors.black),
        ),
        child: const Icon(Icons.arrow_back_ios_new, size: 20),
      ),
    );
  }

  // 处理“粉碎”逻辑
  void _handleCrush() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("💥 负能量已彻底粉碎，无人知晓！")));
    setState(() => step = 0);
  }
}
