import 'package:flutter/material.dart';
import 'data.dart';

class InformationPage extends StatelessWidget {
  final Counselor info;

  const InformationPage({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121217), // 采用深色调以衬托图片8的质感
      body: CustomScrollView(
        slivers: [
          // 顶部导航
          _buildSliverAppBar(context),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // 1. 评分系统 (参照图片8顶部)
                  _buildRatingSection(),

                  const SizedBox(height: 24),
                  // 2. 专家核心信息与介绍
                  _buildExpertIntro(),

                  const SizedBox(height: 32),
                  // 3. 咨询过程 (参照图片8底部的 Exercises)
                  _buildProcessSection(),

                  const SizedBox(height: 120), // 留白给底部按钮
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomCTA(),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: const Color(0xFF121217),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.history, color: Colors.white),
          onPressed: () {},
        ),
      ],
      pinned: true,
    );
  }

  // 1. 评分系统组件
  Widget _buildRatingSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C23),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                info.rating.toString(),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: List.generate(
                    5,
                    (index) => _buildRatingBar(
                      5 - index,
                      [0.9, 0.8, 0.1, 0.05, 0.02][index],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${info.reviewCount} Ratings",
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
              Text(
                "See all",
                style: TextStyle(
                  color: Colors.yellow.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 32, color: Colors.white10),
          // 用户评价快照
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(
                  "https://api.dicebear.com/7.x/avataaars/svg?seed=Lucky",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "匿名用户",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "张医生非常专业，引导我正视了长期的学术压力...",
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(int star, double widthFactor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            "$star",
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LinearProgressIndicator(
              value: widthFactor,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade400),
              minHeight: 3,
            ),
          ),
        ],
      ),
    );
  }

  // 2. 专家介绍
  Widget _buildExpertIntro() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  info.title,
                  style: TextStyle(fontSize: 14, color: Colors.yellow.shade700),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite_border, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          info.intro,
          style: TextStyle(
            color: Colors.grey.shade400,
            height: 1.6,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // 3. 咨询过程（Exercises 风格列表）
  Widget _buildProcessSection() {
    // 模拟数据：问卷问询、外出散心、小屋疏导
    final List<Map<String, String>> steps = [
      {
        "title": "问卷问询环节",
        "time": "15 min",
        "img": "https://picsum.photos/200/201",
      },
      {
        "title": "外出散心环节",
        "time": "30 min",
        "img": "https://picsum.photos/200/202",
      },
      {
        "title": "小屋疏导环节",
        "time": "45 min",
        "img": "https://picsum.photos/200/203",
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "咨询环节流程",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "3 STEPS • 90 MIN TOTAL",
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: steps.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final step = steps[index];
            return Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    step["img"]!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step["title"]!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step["time"]!,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.grey.shade700,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // 底部动作区域
  Widget _buildBottomCTA() {
    return Container(
      color: const Color(0xFF121217),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC6FF00), // 明亮的柠檬绿，参照图片8的高亮色
          foregroundColor: Colors.black,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {},
        child: const Text(
          "开始预约 · ¥299",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
