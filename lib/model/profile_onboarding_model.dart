// lib/model/profile_onboarding_model.dart
class ProfileOnboardingModel {
  final String id;
  final String? username;
  final String? avatarUrl;
  final String? gender;
  final DateTime? birthday;
  final String? zodiac;
  final String? province;
  final String? city;
  final bool profileCompleted;

  ProfileOnboardingModel({
    required this.id,
    this.username,
    this.avatarUrl,
    this.gender,
    this.birthday,
    this.zodiac,
    this.province,
    this.city,
    this.profileCompleted = false,
  });

  factory ProfileOnboardingModel.fromJson(Map<String, dynamic> json) {
    DateTime? bd;
    if (json['birthday'] != null) {
      try {
        bd = DateTime.parse(json['birthday']);
      } catch (_) {
        bd = null;
      }
    }
    return ProfileOnboardingModel(
      id: json['id'] as String,
      username: json['username'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      gender: json['gender'] as String?,
      birthday: bd,
      zodiac: json['zodiac'] as String?,
      province: json['province'] as String?,
      city: json['city'] as String?,
      profileCompleted: json['profile_completed'] as bool? ?? false,
    );
  }
}
