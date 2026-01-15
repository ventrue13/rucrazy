import 'package:flutter/material.dart';
import 'package:mad/pages/bottle.dart';

import 'post.dart';

/// 蛐蛐林/树洞页面
class TreeHolePage extends StatefulWidget {
  final VoidCallback? onBack;
  const TreeHolePage({super.key, this.onBack});

  @override
  State<TreeHolePage> createState() => _TreeHolePageState();
}

class _TreeHolePageState extends State<TreeHolePage> {
  // 当前选中的筛选标签
  String selectedFilter = "全部";
  final List<String> filters = ["全部", "温和吐槽", "疯狂输出", "破防碎碎念"];

  // 模拟全量帖子数据
  final List<Map<String, dynamic>> allPosts = [
    {
      "tag": "疯狂输出",
      "content": "“ 领导说让我周末辛苦下，我直接回了个：有多辛苦？他沉默了。 ”",
      "likes": 88,
      "isLiked": false,
      "tagColor": const Color(0xFFDBEAFE),
      "tagTextColor": const Color(0xFF3B82F6),
    },
    {
      "tag": "破防碎碎念",
      "content": "“ 今天的咖啡没加糖，感觉比我的命还甜一点。 ”",
      "likes": 42,
      "isLiked": true,
      "tagColor": const Color(0xFFFEE2E2),
      "tagTextColor": const Color(0xFFEF4444),
    },
    {
      "tag": "温和吐槽",
      "content": "“ 只要我起得够晚，老板就不能要求我早点到公司。 ”",
      "likes": 15,
      "isLiked": false,
      "tagColor": const Color(0xFFDCFCE7),
      "tagTextColor": const Color(0xFF16A34A),
    },
    {
      "tag": "疯狂输出",
      "content": "“ 既然大家都不想干活，那我们就一起在这里耗着，看谁先疯。 ”",
      "likes": 120,
      "isLiked": false,
      "tagColor": const Color(0xFFDBEAFE),
      "tagTextColor": const Color(0xFF3B82F6),
    },
  ];

  // 根据当前选中的 Tag 过滤列表
  List<Map<String, dynamic>> get filteredPosts {
    if (selectedFilter == "全部") {
      return allPosts;
    }
    return allPosts.where((post) => post['tag'] == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 使用图片中的米黄色背景
      backgroundColor: const Color(0xFFFDFDF0),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildHeader(),
            const SizedBox(height: 20),
            _buildFilterBar(),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                itemCount: filteredPosts.length,
                itemBuilder: (context, index) {
                  return _buildPostCard(filteredPosts[index]);
                },
              ),
            ),
          ],
        ),
      ),
      // 右下角悬浮按钮
      floatingActionButton: _buildFab(),
    );
  }

  // 1. 顶部导航栏
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 返回按钮
          _buildSquareBtn(
            Icons.arrow_back_ios_new,
            () => widget.onBack?.call(),
          ),
          // 标题
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "蛐蛐 🦗",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              Container(
                height: 4,
                width: 45,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
          // 漂流瓶按钮
          _buildSquareBtn(
            Icons.waves,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CyberOceanPage()),
              );
            },
            bgColor: const Color(0xFF3B82F6),
            iconColor: Colors.white,
          ),
        ],
      ),
    );
  }

  // 2. 筛选 Tag 栏
  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: filters.map((filter) {
          bool isSelected = selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedFilter = filter;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(width: 2.5, color: Colors.black),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // 3. 帖子卡片
  Widget _buildPostCard(Map<String, dynamic> post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(width: 3.5, color: Colors.black),
        boxShadow: const [BoxShadow(offset: Offset(8, 8), color: Colors.black)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 帖子分类标签
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: post['tagColor'],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              post['tag'],
              style: TextStyle(
                color: post['tagTextColor'],
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 15),
          // 帖子正文
          Text(
            post['content'],
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          // 底部操作区
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildInteraction(
                post['isLiked'] ? Icons.favorite : Icons.favorite_border,
                post['likes'].toString(),
                post['isLiked'] ? Colors.red : Colors.grey.shade400,
                () {
                  setState(() {
                    post['isLiked'] = !post['isLiked'];
                    post['isLiked'] ? post['likes']++ : post['likes']--;
                  });
                },
              ),
              const SizedBox(width: 25),
              _buildInteraction(
                Icons.chat_bubble_outline,
                "评论",
                Colors.grey.shade400,
                () {
                  debugPrint("点击评论");
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 交互按钮辅助组件
  Widget _buildInteraction(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // 方块功能按钮（返回/漂流瓶）
  Widget _buildSquareBtn(
    IconData icon,
    VoidCallback onTap, {
    Color bgColor = Colors.white,
    Color iconColor = Colors.black,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(width: 2.5, color: Colors.black),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  // 悬浮加号按钮
  Widget _buildFab() {
    return GestureDetector(
      onTap: () => {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PostPage()),
        ),
      },
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(width: 3.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(5, 5), color: Colors.black),
          ],
        ),
        child: const Icon(Icons.add, size: 35, color: Colors.black),
      ),
    );
  }
}
