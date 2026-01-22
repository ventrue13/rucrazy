/// Supabase Table: [pet_config]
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

/// Supabase Table: [user_pets]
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
