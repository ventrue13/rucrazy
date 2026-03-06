class Post {
  final Map<String, dynamic> raw;

  Post(this.raw);

  int get id => raw['id'] is int
      ? raw['id'] as int
      : int.tryParse(raw['id']?.toString() ?? '') ?? 0;

  bool get isAnonymous => raw['is_anonymous'] == true;

  Map<String, dynamic>? get author => raw['profiles'] as Map<String, dynamic>?;

  String get displayName {
    if (isAnonymous) return '神秘路人';
    return author?['username'] ?? '路人';
  }

  String? get displayAvatar {
    if (isAnonymous) return null;
    return author?['avatar_url'] as String?;
  }

  String? get gender {
    return author?['gender'] as String?;
  }

  DateTime? get birthday {
    final b = author?['birthday'];
    if (b == null) return null;
    try {
      return DateTime.parse(b.toString());
    } catch (_) {
      return null;
    }
  }

  int? get age {
    final bd = birthday;
    if (bd == null) return null;
    final now = DateTime.now();
    int age = now.year - bd.year;
    if (now.month < bd.month || (now.month == bd.month && now.day < bd.day)) {
      age--;
    }
    return age;
  }

  bool get canChat => !isAnonymous && author?['id'] != null;
}
