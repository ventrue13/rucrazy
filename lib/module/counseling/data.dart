// 定义专家模型
class Counselor {
  final String name; // 专家姓名
  final String title; // 专家职称
  final String price; // 咨询价格
  final String workTime; // 工作时间
  final String serviceType; // 服务类型
  final String intro; // 介绍内容

  // 构造函数
  const Counselor({
    required this.name,
    required this.title,
    required this.price,
    required this.workTime,
    required this.serviceType,
    required this.intro,
  });
}
