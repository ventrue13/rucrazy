import 'package:flutter/material.dart';

import 'data.dart';
import 'information.dart';

class CounselingPage extends StatelessWidget {
  const CounselingPage({super.key});

  final List<Counselor> counselors = const [
    Counselor(
      name: "张心安",
      title: "资深心理医生",
      price: "299",
      workTime: "09:00-18:00",
      serviceType: "线上/线下",
      intro: "长期关注高压人群的精神健康，擅长通过“发疯导向疗法”引导用户与内在焦虑和解。曾获赛博心理协会颁发的“最具同理心专家奖”。",
    ),
    Counselor(
      name: "李疗愈",
      title: "青年压力导师",
      price: "199",
      workTime: "14:00-22:00",
      serviceType: "仅线上",
      intro: "专注于青年压力管理，提供线上心理支持与指导，帮助用户有效应对生活与工作的挑战。",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 背景色采用全站统一的浅米黄色
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // 1. 顶部返回与标题栏
            _buildAppBar(context),
            const SizedBox(height: 20),
            // 2. 咨询列表
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: counselors.length, // 列表长度
                // 每一个列表项的生成逻辑
                itemBuilder: (context, index) {
                  final item = counselors[index]; // 获取当前的咨询师数据
                  return _buildCounselorCard(
                    info: item,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // 这里你可以根据需要，把 item 传给详情页
                          builder: (context) => InformationPage(info: item),
                        ),
                      );
                    },
                  );
                },
                // 每个卡片之间的间距
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 25),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 顶部导航栏
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(width: 2.5, color: Colors.black),
                boxShadow: const [
                  BoxShadow(offset: Offset(2, 2), color: Colors.black),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 20),
            ),
          ),
          const SizedBox(width: 20),
          const Text(
            "预约咨询",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  // 咨询师卡片组件 (还原 image_8891f2)
  Widget _buildCounselorCard({required Counselor info, VoidCallback? onTap}) {
    return GestureDetector(
      // 点击整个卡片跳转到专家详情页
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(width: 3.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(8, 8), color: Colors.black),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 头部信息：头像、名称、价格
            Row(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    shape: BoxShape.circle,
                    border: Border.all(width: 2.5, color: Colors.black),
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 40,
                    color: Color(0xFF1E40AF),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        info.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "¥${info.price}/次",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFF97316), // 橙色价格
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // 中间详细信息：工作时间、服务方式
            _buildInfoRow(Icons.access_time, "工作时间: ${info.workTime}"),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.groups, "服务方式: ${info.serviceType}"),
            const SizedBox(height: 25),
            // 底部操作按钮
            Row(
              children: [
                Expanded(
                  child: _buildActionBtn(
                    icon: Icons.videocam,
                    label: "视频通话",
                    bgColor: Colors.black,
                    textColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildActionBtn(
                    icon: Icons.phone,
                    label: "拨打电话",
                    bgColor: Colors.white,
                    textColor: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 辅助组件：详细信息行
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // 辅助组件：动作按钮
  Widget _buildActionBtn({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(width: 2.5, color: Colors.black),
        boxShadow: bgColor == Colors.black
            ? null
            : const [BoxShadow(offset: Offset(0, 3), color: Colors.black)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
