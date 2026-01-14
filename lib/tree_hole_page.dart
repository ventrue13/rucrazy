import 'package:flutter/material.dart';

class TreeHolePage extends StatelessWidget {
  final Function(int)? onNavigate;
  const TreeHolePage({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => onNavigate?.call(0),
        ),
        title: const Text(
          "蛐蛐专区 🦗",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {},
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildPostCard("蛐蛐领导", "画大饼也要讲究逻辑吧，这饼大的我都咽不下去了...", "刚刚"),
          const SizedBox(height: 20),
          _buildPostCard("破防碎碎念", "为什么我的电脑在周五下午总是会自动重启，它是不是也想提前下班？", "5分钟前"),
        ],
      ),
    );
  }

  Widget _buildPostCard(String tag, String content, String time) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(width: 2),
        boxShadow: const [BoxShadow(offset: Offset(4, 4), color: Colors.black)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    color: Colors.blue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                time,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(content, style: const TextStyle(fontSize: 16, height: 1.5)),
          const SizedBox(height: 15),
          const Align(
            alignment: Alignment.centerRight,
            child: Icon(Icons.favorite_border, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
