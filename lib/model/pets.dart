// model/pet_models.dart

enum PetCategory { capybara, panda, cat, dog, bird, other }

/// 宠物配置（对应 pet_config 表）
class PetConfig {
  final String id;
  final PetCategory category;
  final String name;
  final String icon; // 对应数据库的 emoji
  final String age; // 对应数据库的 age_text
  final String sex;
  final List<String> tags;
  final String description;
  final String baseImageUrl;

  const PetConfig({
    required this.id,
    required this.category,
    required this.name,
    required this.icon,
    required this.age,
    required this.sex,
    required this.tags,
    required this.description,
    this.baseImageUrl = "",
  });

  // 从 Supabase 数据转换
  factory PetConfig.fromMap(Map<String, dynamic> map) {
    return PetConfig(
      id: map['id'] ?? '',
      category: _parseCategory(map['category']),
      name: map['name'] ?? '未知',
      icon: map['emoji'] ?? '🐾', // 数据库字段是 emoji
      age: map['age_text'] ?? '未知',
      sex: map['sex'] ?? 'U',
      tags: List<String>.from(map['tags'] ?? []),
      description: map['description'] ?? '',
      baseImageUrl: map['base_image'] ?? '',
    );
  }

  static PetCategory _parseCategory(String? cat) {
    switch (cat) {
      case 'panda':
        return PetCategory.panda;
      case 'capybara':
        return PetCategory.capybara;
      case 'dog':
        return PetCategory.dog;
      case 'cat':
        return PetCategory.cat;
      case 'bird':
        return PetCategory.bird;
      default:
        return PetCategory.other;
    }
  }
}

/// 用户宠物（对应 user_pets 表）
class UserPet {
  final String id;
  final String petConfigId;
  String nickname;

  // 数值
  int hunger;
  int energy;
  int intimacy;
  int activity;
  int happiness; // 兼容旧字段
  int level;

  // 日记列表 (需要单独从 pet_logs 表加载)
  List<PetLog> logs;

  UserPet({
    required this.id,
    required this.petConfigId,
    required this.nickname,
    this.hunger = 80,
    this.energy = 90,
    this.intimacy = 0,
    this.activity = 60,
    this.happiness = 80,
    this.level = 1,
    this.logs = const [],
  });

  factory UserPet.fromMap(Map<String, dynamic> map) {
    return UserPet(
      id: map['id'],
      petConfigId: map['pet_type_id'] ?? '',
      nickname: map['nickname'] ?? '宠物',
      hunger: map['hunger'] ?? 80,
      energy: map['energy'] ?? 90,
      intimacy: map['intimacy'] ?? 0,
      activity: map['activity'] ?? 60,
      happiness: map['happiness'] ?? 80,
      level: map['level'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nickname': nickname,
      'hunger': hunger,
      'energy': energy,
      'intimacy': intimacy,
      'activity': activity,
      'happiness': happiness,
      'level': level,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  String get statusText {
    if (energy < 30) return "困倦中...💤";
    if (hunger < 50) return "饿饿饭饭...🥣";
    if (activity > 80) return "嗨起来！🎉";
    return "悠闲发呆 🌱";
  }
}

/// 宠物日记（对应 pet_logs 表）
class PetLog {
  final DateTime time;
  final String action;
  final String description;
  final bool isImportant;

  PetLog({
    required this.time,
    required this.action,
    required this.description,
    this.isImportant = false,
  });

  factory PetLog.fromMap(Map<String, dynamic> map) {
    return PetLog(
      time: DateTime.tryParse(map['created_at'])?.toLocal() ?? DateTime.now(),
      action: map['action_type'] ?? '',
      description: map['description'] ?? '',
      isImportant: map['is_important'] ?? false,
    );
  }
}
