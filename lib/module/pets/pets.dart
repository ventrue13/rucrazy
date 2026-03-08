import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/pets.dart';

class PetsPage extends StatefulWidget {
  const PetsPage({super.key});

  @override
  State<PetsPage> createState() => _PetsPageState();
}

class _PetsPageState extends State<PetsPage> with TickerProviderStateMixin {
  // 获取 Supabase 客户端实例
  final _supabase = Supabase.instance.client;

  // 状态控制
  bool _hasAdopted = false; // 是否已领养
  bool _isLoading = true; // 是否加载中

  // 数据对象
  UserPet? _myPet;
  PetConfig? _myPetConfig;
  List<PetConfig> _allConfigs = []; // 从数据库加载的所有宠物配置

  // 动画控制器 (用于互动反馈)
  late AnimationController _feedbackController;
  String _feedbackText = "";
  IconData? _feedbackIcon;

  // 情绪分析结果 (模拟)
  String _emotionalReport = "暂无数据";

  @override
  void initState() {
    super.initState();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _loadData();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  // --- 核心：加载真实数据 ---
  Future<void> _loadData() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      setState(() => _isLoading = true);

      // 1. 获取所有宠物配置 (用于领养列表)
      final configResponse = await _supabase.from('pet_config').select();
      _allConfigs = (configResponse as List)
          .map((e) => PetConfig.fromMap(e))
          .toList();
      debugPrint("1");

      // 2. 检查用户是否已领养宠物
      final petResponse = await _supabase
          .from('user_pets')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      debugPrint("2");

      if (petResponse != null) {
        _myPet = UserPet.fromMap(petResponse);
        // 匹配对应的配置信息
        _myPetConfig = _allConfigs.firstWhere(
          (c) => c.id == _myPet!.petConfigId,
          orElse: () => _allConfigs.first,
        );
        _hasAdopted = true;

        // 3. 加载最近的日记 (限制50条)
        final logResponse = await _supabase
            .from('pet_logs')
            .select()
            .eq('user_pet_id', _myPet!.id)
            .order('created_at', ascending: false) // 倒序
            .limit(50);

        // 转换日志数据
        _myPet!.logs = (logResponse as List)
            .map((e) => PetLog.fromMap(e))
            .toList();
      }
    } catch (e) {
      debugPrint("Error loading pet data: $e");
      _showToast("加载数据失败，请检查网络");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- 核心：数据库写入逻辑 (领养) ---
  Future<void> _confirmAdoption(PetConfig config) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("确定要领养 ${config.name} 吗？"),
        content: Text(config.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("再看看"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            onPressed: () async {
              Navigator.pop(context); // 关闭弹窗
              setState(() => _isLoading = true);

              try {
                // 1. 插入 user_pets
                final petRes = await _supabase
                    .from('user_pets')
                    .insert({
                      'user_id': userId,
                      'pet_type_id': config.id,
                      'nickname': config.name,
                      'hunger': 80,
                      'energy': 90,
                      'intimacy': 10,
                      'activity': 60,
                    })
                    .select()
                    .single();

                final newPetId = petRes['id'];

                // 2. 插入第一条 pet_logs
                await _supabase.from('pet_logs').insert({
                  'user_pet_id': newPetId,
                  'action_type': 'adopt',
                  'description': '我们相遇了！',
                  'is_important': true,
                });

                // 3. 重新加载数据以更新状态
                await _loadData();
              } catch (e) {
                debugPrint("Adopt error: $e");
                _showToast("领养失败: $e");
                setState(() => _isLoading = false);
              }
            },
            child: const Text("确认带走", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- 核心：互动逻辑 (带数据库同步) ---
  Future<void> _handleInteraction(String type) async {
    if (_myPet == null) return;

    // 1. 计算数值变化逻辑
    String msg = "";
    IconData icon = Icons.star;
    int hungerDelta = 0;
    int energyDelta = 0;
    int intimacyDelta = 0;
    int activityDelta = 0;

    switch (type) {
      case "feed":
        if (_myPet!.hunger >= 95) {
          _showToast("太撑啦！");
          return;
        }
        hungerDelta = 20;
        energyDelta = 5;
        intimacyDelta = 2;
        msg = "Yummy!";
        icon = Icons.restaurant;
        break;
      case "play":
        if (_myPet!.energy < 20) {
          _showToast("太累了，想睡觉...");
          return;
        }
        hungerDelta = -10;
        energyDelta = -15;
        intimacyDelta = 5;
        activityDelta = 10;
        msg = "开心!";
        icon = Icons.sports_baseball;
        break;
      case "sleep":
        energyDelta = 50;
        hungerDelta = -10;
        activityDelta = -20;
        msg = "晚安 zZZ";
        icon = Icons.bedtime;
        break;
      case "clean":
        intimacyDelta = 3;
        activityDelta = 5;
        msg = "香喷喷";
        icon = Icons.bubble_chart;
        break;
      case "touch":
        intimacyDelta = 1;
        activityDelta = 2;
        msg = "蹭蹭~";
        icon = Icons.favorite;
        break;
      case "praise":
        intimacyDelta = 2;
        activityDelta = 5;
        msg = "骄傲!";
        icon = Icons.thumb_up;
        break;
    }

    // 2. 乐观 UI 更新 (立即更新界面)
    setState(() {
      _myPet!.hunger = (_myPet!.hunger + hungerDelta).clamp(0, 100);
      _myPet!.energy = (_myPet!.energy + energyDelta).clamp(0, 100);
      _myPet!.intimacy += intimacyDelta;
      _myPet!.activity = (_myPet!.activity + activityDelta).clamp(0, 100);

      // 插入本地日志用于立即显示
      _myPet!.logs.add(
        PetLog(time: DateTime.now(), action: type, description: msg),
      );
    });

    // 3. 播放反馈动画
    _feedbackText = intimacyDelta > 0 ? "+$intimacyDelta 亲密" : msg;
    _feedbackIcon = icon;
    _feedbackController
        .forward(from: 0)
        .then((_) => _feedbackController.reverse());
    _analyzeEmotionalImpact();

    // 4. 后台数据库同步 (Fire and Forget)
    try {
      await Future.wait([
        _supabase
            .from('user_pets')
            .update({
              'hunger': _myPet!.hunger,
              'energy': _myPet!.energy,
              'intimacy': _myPet!.intimacy,
              'activity': _myPet!.activity,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', _myPet!.id),

        _supabase.from('pet_logs').insert({
          'user_pet_id': _myPet!.id,
          'action_type': type,
          'description': msg,
          'is_important': false,
        }),
      ]);
    } catch (e) {
      debugPrint("Sync Error: $e");
      // 实际项目中可能需要在这里处理回滚
    }
  }

  void _analyzeEmotionalImpact() {
    // 简单模拟情绪反馈文案
    _emotionalReport = "${_myPet!.nickname} 今天一直陪着你，看起来很开心。";
  }

  void _showToast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ====================== UI 构建部分 ======================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0), // 米色背景
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _hasAdopted
            ? _buildDashboardView() // 阶段二：已领养
            : _buildAdoptionView(), // 阶段一：领养界面
      ),
    );
  }

  // --- 阶段一：领养界面 (参考 Image 1) ---
  Widget _buildAdoptionView() {
    return DefaultTabController(
      length: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopBar("寻找你的灵魂伴侣"),
          const SizedBox(height: 10),
          // 分类 Tabs
          TabBar(
            isScrollable: true,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF4ADE80),
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            tabs: const [
              Tab(text: "熊猫"),
              Tab(text: "卡皮巴拉"),
              Tab(text: "修勾"),
              Tab(text: "猫咪"),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: TabBarView(
              children: [
                _buildPetList(PetCategory.panda),
                _buildPetList(PetCategory.capybara),
                _buildPetList(PetCategory.dog),
                _buildPetList(PetCategory.cat),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 通用顶部栏 (包含返回按钮)
  Widget _buildTopBar(String title) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 5),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPetList(PetCategory category) {
    // 使用 _allConfigs 真实数据
    final list = _allConfigs.where((p) => p.category == category).toList();
    if (list.isEmpty) return const Center(child: Text("暂无此类宠物"));

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: list.length,
      separatorBuilder: (c, i) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final pet = list[index];
        return _buildAdoptionCard(pet);
      },
    );
  }

  // 领养卡片 (Image 1 风格)
  Widget _buildAdoptionCard(PetConfig pet) {
    Color cardColor;
    switch (pet.category) {
      case PetCategory.panda:
        cardColor = const Color(0xFFE0F2FE);
        break; // 蓝
      case PetCategory.capybara:
        cardColor = const Color(0xFFDCFCE7);
        break; // 绿
      case PetCategory.dog:
        cardColor = const Color(0xFFFAE8FF);
        break; // 紫
      default:
        cardColor = const Color(0xFFFFF7ED); // 橙
    }

    return GestureDetector(
      onTap: () => _confirmAdoption(pet),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            // 左侧：圆形头像区域
            Container(
              width: 100,
              height: 120,
              decoration: const BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  // 这里用 emoji 演示，如果你有 baseImageUrl 可以用 Image.network
                  child: Text(pet.icon, style: const TextStyle(fontSize: 40)),
                ),
              ),
            ),
            // 右侧：信息
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          pet.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Icon(
                          pet.sex == 'DD' ? Icons.male : Icons.female,
                          color: Colors.black54,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${pet.age} · ${pet.description}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // 标签行
                    Row(
                      children: pet.tags
                          .map(
                            (tag) => Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            // 最右侧图标
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.add_circle_outline, color: Colors.black26),
            ),
          ],
        ),
      ),
    );
  }

  // --- 阶段二：已领养主控台 (参考 Image 2/3) ---
  Widget _buildDashboardView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          _buildPetHeader(), // 包含返回按钮的头部
          const SizedBox(height: 20),
          _buildPetStatusRing(), // 核心：宠物状态环 (Image 2)
          const SizedBox(height: 30),
          _buildInteractionGrid(), // 互动按钮 (Image 3)
          const SizedBox(height: 30),
          _buildFootprintsSection(), // 治愈日记 / 足迹
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // 修复后的头部：包含返回按钮
  Widget _buildPetHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          // 1. 返回按钮
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 22,
              color: Colors.black87,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 5),

          // 2. 中间：欢迎语与昵称
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Good Morning!",
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _myPet?.nickname ?? "Pet",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // 3. 右侧：日记本入口
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.menu_book_rounded,
                size: 24,
                color: Colors.black87,
              ),
              onPressed: _showDiaryPage,
            ),
          ),
        ],
      ),
    );
  }

  // 核心：环绕进度条组件
  Widget _buildPetStatusRing() {
    return Center(
      child: SizedBox(
        width: 300,
        height: 300,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. 四维属性绘制器
            CustomPaint(
              size: const Size(280, 280),
              painter: QuadStatPainter(
                hunger: (_myPet?.hunger ?? 0).toDouble(),
                energy: (_myPet?.energy ?? 0).toDouble(),
                intimacy: (_myPet?.intimacy ?? 0).toDouble(),
                activity: (_myPet?.activity ?? 0).toDouble(),
              ),
            ),
            // 2. 中央宠物显示
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    _myPetConfig?.icon ?? "🐾",
                    style: const TextStyle(fontSize: 80),
                  ),
                  // 互动反馈动画
                  FadeTransition(
                    opacity: _feedbackController,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0),
                        end: const Offset(0, -0.5),
                      ).animate(_feedbackController),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _feedbackIcon ?? Icons.favorite,
                            color: Colors.pink,
                            size: 30,
                          ),
                          Text(
                            _feedbackText,
                            style: const TextStyle(
                              color: Colors.pink,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 互动网格 (分类操作)
  Widget _buildInteractionGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "互动陪伴",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildActionButton(
                Icons.dining_outlined,
                "喂食",
                Colors.orange,
                () => _handleInteraction("feed"),
              ),
              _buildActionButton(
                Icons.water_drop_outlined,
                "洗澡",
                Colors.blue,
                () => _handleInteraction("clean"),
              ),
              _buildActionButton(
                Icons.sports_baseball_outlined,
                "玩耍",
                Colors.green,
                () => _handleInteraction("play"),
              ),
              _buildActionButton(
                Icons.bedtime_outlined,
                "睡觉",
                Colors.purple,
                () => _handleInteraction("sleep"),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // 随手互动区 (触摸/夸夸)
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildQuickAction("👋 摸摸头", () => _handleInteraction("touch")),
                Container(height: 20, width: 1, color: Colors.grey.shade300),
                _buildQuickAction("👍 夸夸它", () => _handleInteraction("praise")),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  // 足迹区域
  Widget _buildFootprintsSection() {
    if (_myPet == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "今日足迹",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                _myPet!.statusText,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            // 显示最近3条
            itemCount: _myPet!.logs.length > 3 ? 3 : _myPet!.logs.length,
            itemBuilder: (context, index) {
              // 倒序显示，最新的在最上面 (logs 数据已经是倒序加载的了)
              final log = _myPet!.logs[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    Text(
                      DateFormat('HH:mm').format(log.time),
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "${log.action}: ${log.description}",
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- 日记本页面 (Image 4) ---
  void _showDiaryPage() {
    if (_myPet == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Color(0xFFFFF8E1), // 纸张黄
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // 顶部
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "图鉴日志 📒",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(),
            // 内容：使用 GridView 模拟 Image 4 的贴纸效果
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: _myPet!.logs.length,
                itemBuilder: (context, index) {
                  final log = _myPet!.logs[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                          offset: const Offset(2, 2),
                        ),
                      ],
                      border: Border.all(
                        color: log.isImportant
                            ? Colors.orange
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        // 模拟拍立得图片区域
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Icon(
                                log.action == 'play'
                                    ? Icons.sports_baseball
                                    : Icons.dining,
                                size: 40,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          log.description,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                        ),
                        Text(
                          DateFormat('MM-dd HH:mm').format(log.time),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // 底部：情绪报告
            Container(
              padding: const EdgeInsets.all(15),
              color: Colors.orange.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const Icon(Icons.psychology, color: Colors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _emotionalReport,
                      style: const TextStyle(fontSize: 12, color: Colors.brown),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 自定义 Painter 用于绘制 Image 2 风格的环绕进度条
class QuadStatPainter extends CustomPainter {
  final double hunger;
  final double energy;
  final double intimacy;
  final double activity;

  QuadStatPainter({
    required this.hunger,
    required this.energy,
    required this.intimacy,
    required this.activity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 12.0;

    // 背景圈
    final bgPaint = Paint()
      ..color = Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // 绘制四个弧形进度条
    // 1. 左上：饱食 (橙色)
    _drawArc(
      canvas,
      center,
      radius,
      strokeWidth,
      -math.pi,
      hunger / 100 * (math.pi / 2),
      Colors.orange,
    );

    // 2. 右上：精力 (蓝色)
    _drawArc(
      canvas,
      center,
      radius,
      strokeWidth,
      -math.pi / 2,
      energy / 100 * (math.pi / 2),
      Colors.blue,
    );

    // 3. 右下：活跃 (绿色)
    _drawArc(
      canvas,
      center,
      radius,
      strokeWidth,
      0,
      activity / 100 * (math.pi / 2),
      Colors.green,
    );

    // 4. 左下：亲密 (粉色) - 注意亲密度可能 > 100，这里做 clamp 显示
    double intimacyProgress = (intimacy / 100).clamp(0.0, 1.0);
    _drawArc(
      canvas,
      center,
      radius,
      strokeWidth,
      math.pi / 2,
      intimacyProgress * (math.pi / 2),
      Colors.pink,
    );
  }

  void _drawArc(
    Canvas canvas,
    Offset center,
    double radius,
    double strokeWidth,
    double startAngle,
    double sweepAngle,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // 留一点空隙
    const gap = 0.1;
    if (sweepAngle.abs() > gap) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + gap,
        sweepAngle - gap,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant QuadStatPainter old) => true;
}
