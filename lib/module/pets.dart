import 'package:flutter/material.dart';

import '../data.dart';

// --- Data Models ---

class PetConfig {
  final String id;
  final String name;
  final String? icon;
  final String? baseImage;

  PetConfig({required this.id, required this.name, this.icon, this.baseImage});

  factory PetConfig.fromMap(Map<String, dynamic> map) => PetConfig(
    id: map['id'],
    name: map['name'],
    icon: map['emoji'],
    baseImage: map['base_image'],
  );
}

class UserPet {
  final String id;
  final String petTypeId;
  final String? nickname;
  int hunger;
  int happiness;
  int level;

  UserPet({
    required this.id,
    required this.petTypeId,
    this.nickname,
    required this.hunger,
    required this.happiness,
    required this.level,
  });

  factory UserPet.fromMap(Map<String, dynamic> map) => UserPet(
    id: map['id'],
    petTypeId: map['pet_type_id'],
    nickname: map['nickname'],
    hunger: map['hunger'] ?? 0,
    happiness: map['happiness'] ?? 0,
    level: map['level'] ?? 1,
  );
}

// --- Page Widget ---

class PetsPage extends StatefulWidget {
  const PetsPage({super.key});

  @override
  State<PetsPage> createState() => _PetsPageState();
}

class _PetsPageState extends State<PetsPage> {
  final _nameController = TextEditingController();
  bool _isInitialLoading = true;

  List<PetConfig> _configs = [];
  List<UserPet> _myPets = [];
  UserPet? _selectedPet;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  /// 仅在页面进入时加载一次
  Future<void> _loadInitialData() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final results = await Future.wait([
        supabase.from('pet_config').select(),
        supabase.from('user_pets').select().eq('user_id', userId),
      ]);

      _configs = (results[0] as List).map((e) => PetConfig.fromMap(e)).toList();
      _myPets = (results[1] as List).map((e) => UserPet.fromMap(e)).toList();

      if (_myPets.isNotEmpty) {
        _selectedPet = _myPets.first;
      }
    } catch (e) {
      debugPrint("Init Error: $e");
    } finally {
      setState(() => _isInitialLoading = false);
    }
  }

  void _showAdoptionSheet() {
    String? selectedConfigId = _configs.isNotEmpty ? _configs.first.id : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 25,
            right: 25,
            top: 25,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "领养你的新伙伴 🐾",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: selectedConfigId,
                decoration: const InputDecoration(
                  labelText: "选择种类",
                  border: OutlineInputBorder(),
                ),
                items: _configs
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          c.icon == null ? c.name : "${c.icon} ${c.name}",
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setSheetState(() => selectedConfigId = val),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "给它取个名字",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () => _handleAdopt(selectedConfigId!),
                child: const Text(
                  "确认领养",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAdopt(String configId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await supabase.from('user_pets').insert({
        'user_id': userId,
        'pet_type_id': configId,
        'nickname': _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        'hunger': 80,
        'happiness': 80,
        'level': 1,
      });
      _nameController.clear();
      if (mounted) Navigator.pop(context);
      _loadInitialData();
    } catch (e) {
      debugPrint("Adoption Error: $e");
    }
  }

  /// 优化后的喂食逻辑：无弹窗，本地直接更新 UI
  Future<void> _handleFeed() async {
    if (_selectedPet == null) return;

    final oldHunger = _selectedPet!.hunger;
    final newHunger = (oldHunger + 10).clamp(0, 100);

    try {
      await supabase
          .from('user_pets')
          .update({'hunger': newHunger})
          .eq('id', _selectedPet!.id);
      setState(() {
        _selectedPet!.hunger = newHunger;
      });
    } catch (e) {
      _showSnackBar("喂食失败，请检查网络", Colors.red);
    }
  }

  /// 优化后的互动逻辑
  Future<void> _handlePlay() async {
    if (_selectedPet == null) return;
    if (_selectedPet!.hunger <= 10) {
      _showSnackBar("宠物太饿了，先喂它吧！", Colors.red);
      return;
    }

    final oldHunger = _selectedPet!.hunger;
    final oldHappiness = _selectedPet!.happiness;
    final newHunger = (oldHunger - 10).clamp(0, 100);
    final newHappiness =
        (newHunger < 50 ? oldHappiness - 10 : oldHappiness + 10).clamp(0, 100);

    try {
      await supabase
          .from('user_pets')
          .update({'hunger': newHunger, 'happiness': newHappiness})
          .eq('id', _selectedPet!.id);
      setState(() {
        _selectedPet!.hunger = newHunger;
        _selectedPet!.happiness = newHappiness;
      });
    } catch (e) {
      _showSnackBar("互动失败", Colors.red);
    }
  }

  // --- 通用工具：显示提示 ---
  void _showSnackBar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: _isInitialLoading
            ? const Center(child: CircularProgressIndicator())
            : _buildMainContent(),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_myPets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("🐾", style: TextStyle(fontSize: 80)),
            const SizedBox(height: 20),
            const Text("你还没有宠物哦", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _showAdoptionSheet,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              child: const Text("立即领养", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
    final currentConfig = _configs.firstWhere(
      (c) => c.id == _selectedPet!.petTypeId,
      orElse: () => PetConfig(id: 'unknown', name: '未知生物'),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildPetSelector(),
          const SizedBox(height: 20),
          _buildPetStage(currentConfig),
          const SizedBox(height: 20),
          // 这里的进度条会随着 setState 立即变化
          _buildStatBar(
            "饥饿度",
            _selectedPet!.hunger / 100,
            "${_selectedPet!.hunger}/100",
            Colors.orange,
          ),
          _buildStatBar(
            "快乐度",
            _selectedPet!.happiness / 100,
            "${_selectedPet!.happiness}/100",
            Colors.pinkAccent,
          ),
          _buildStatBar(
            "等级",
            _selectedPet!.level / 10,
            "Lv.${_selectedPet!.level}",
            Colors.blue,
          ),
          const SizedBox(height: 20),
          _buildAddButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        const Text(
          "情绪萌宠 🐾",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildPetSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _myPets.map((pet) {
          bool isSelected = _selectedPet?.id == pet.id;
          final config = _configs.firstWhere((c) => c.id == pet.petTypeId);
          return GestureDetector(
            onTap: () => setState(() => _selectedPet = pet),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(width: 2, color: Colors.black),
              ),
              child: Text(
                (config.icon == null ? "" : "${config.icon} ") +
                    (pet.nickname ?? config.name),
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPetStage(PetConfig config) {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9C4),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 优先从 URL 读取图标
          config.baseImage != null && config.baseImage!.isNotEmpty
              ? Image.network(
                  config.baseImage!,
                  height: 120,
                  errorBuilder: (c, e, s) =>
                      Text(config.icon ?? "🐾", style: TextStyle(fontSize: 80)),
                )
              : Text(config.icon ?? "🐾", style: TextStyle(fontSize: 80)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildActionButton("喂食", _handleFeed),
              const SizedBox(width: 15),
              _buildActionButton("互动", _handlePlay),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 2, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(2, 2), color: Colors.black),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildStatBar(String label, double val, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(width: 2, color: Colors.black),
        ),
        child: Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: val,
                  color: color,
                  backgroundColor: Colors.grey.shade100,
                  minHeight: 10,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return TextButton.icon(
      onPressed: _showAdoptionSheet,
      icon: const Icon(Icons.add, color: Colors.black),
      label: const Text(
        "领养更多宠物",
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
    );
  }
}
