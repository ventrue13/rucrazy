// data.dart
class Counselor {
  final String name;
  final String title;
  final String price;
  final String workTime;
  final String serviceType;
  final String intro;
  final double rating; // 新增：评分
  final int reviewCount; // 新增：评价数
  final String avatarUrl; // 新增：头像

  const Counselor({
    required this.name,
    required this.title,
    required this.price,
    required this.workTime,
    required this.serviceType,
    required this.intro,
    this.rating = 5.0,
    this.reviewCount = 0,
    this.avatarUrl = "https://api.dicebear.com/7.x/avataaars/svg?seed=default",
  });
}
