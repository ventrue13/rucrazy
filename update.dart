import 'dart:io';

void main() {
  final file = File('lib/page/treehole.dart');
  var content = file.readAsStringSync();

  // 1. Add _searchKeyword
  content = content.replaceFirst(
    'String _selectedSubTag = "全部";',
    'String _selectedSubTag = "全部";\n  String? _searchKeyword;',
  );

  // 2. Update _tabController.addListener to clear _searchKeyword
  content = content.replaceFirst(
    '_fetchPosts();\n    });',
    'setState(() => _searchKeyword = null);\n      _fetchPosts();\n    });',
  );

  // 3. Update _buildSubTabBar onTap to clear _searchKeyword
  content = content.replaceFirst(
    'setState(() => _selectedSubTag = tag);',
    'setState(() {\n                  _selectedSubTag = tag;\n                  _searchKeyword = null;\n                });',
  );

  // 4. Update _fetchPosts
  final oldQueryBlock = '''        if (_selectedSubTag == "视频") {
          query = query.not('video_url', 'is', null);
        } else if (_selectedSubTag == "同城") {
          query = query.eq('tag', 'nearby');
        } else if (_selectedSubTag == "推荐") {
          // 推荐逻辑可以更复杂，目前先按最新
        } else if (_selectedSubTag == "实时") {
          // 实时就是按时间倒序，已经是默认逻辑
        } else if (_selectedSubTag != "全部") {
          query = query.eq('tag', _selectedSubTag);
        }

        final data = await query.order('created_at', ascending: false);''';

  final newQueryBlock =
      '''        if (_searchKeyword != null && _searchKeyword!.isNotEmpty) {
          query = query.ilike('content', '%\$_searchKeyword%');
        }

        if (_selectedSubTag == "视频") {
          query = query.not('video_url', 'is', null);
        } else if (_selectedSubTag == "同城") {
          query = query.eq('tag', 'nearby');
        } else if (_selectedSubTag != "全部" && _selectedSubTag != "推荐" && _selectedSubTag != "实时") {
          query = query.eq('tag', _selectedSubTag);
        }

        if (_selectedSubTag == "推荐") {
          query = query.order('like_count', ascending: false).order('created_at', ascending: false);
        } else {
          query = query.order('created_at', ascending: false);
        }

        final data = await query;''';

  content = content.replaceFirst(oldQueryBlock, newQueryBlock);

  // 5. Update _buildDiscoveryPage to include filter UI
  final oldDiscoveryPage = '''  Widget _buildDiscoveryPage() {
    return Column(
      children: [
        // 二级标签横向滚动列表
        _buildSubTabBar(),
        const Divider(height: 1, color: Color(0xFFF0F0F0)),
        Expanded(child: _buildFeed()),
      ],
    );
  }''';

  final newDiscoveryPage = '''  Widget _buildDiscoveryPage() {
    return Column(
      children: [
        // 二级标签横向滚动列表
        _buildSubTabBar(),
        const Divider(height: 1, color: Color(0xFFF0F0F0)),
        if (_searchKeyword != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text("搜索: \$_searchKeyword"),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() => _searchKeyword = null);
                _fetchPosts();
              },
              backgroundColor: Colors.amber.withOpacity(0.2),
              side: BorderSide.none,
            ),
          ),
        Expanded(child: _buildFeed()),
      ],
    );
  }''';

  content = content.replaceFirst(oldDiscoveryPage, newDiscoveryPage);

  // 6. Update _buildHotActivityItem signature and call
  content = content.replaceAll(
    '_buildHotActivityItem(1, "北京黑色羽绒服大赛", "爆", Colors.red),',
    '_buildHotActivityItem(1, "北京黑色羽绒服大赛", "爆", Colors.red, onTap: () { setState(() => _searchKeyword = "北京黑色羽绒服大赛"); _fetchPosts(); }),',
  );
  content = content.replaceAll(
    '_buildHotActivityItem(2, "春日发呆挑战", "热", Colors.orange),',
    '_buildHotActivityItem(2, "春日发呆挑战", "热", Colors.orange, onTap: () { setState(() => _searchKeyword = "春日发呆挑战"); _fetchPosts(); }),',
  );
  content = content.replaceAll(
    '_buildHotActivityItem(3, "假如我是个疯子", "新", Colors.blue),',
    '_buildHotActivityItem(3, "假如我是个疯子", "新", Colors.blue, onTap: () { setState(() => _searchKeyword = "假如我是个疯子"); _fetchPosts(); }),',
  );

  content = content.replaceFirst(
    'Widget _buildHotActivityItem(\n    int rank,\n    String title,\n    String tag,\n    Color tagColor,\n  ) {',
    'Widget _buildHotActivityItem(\n    int rank,\n    String title,\n    String tag,\n    Color tagColor,\n    {VoidCallback? onTap}\n  ) {',
  );

  content = content.replaceFirst(
    'Widget _buildHotActivityItem(\n    int rank,\n    String title,\n    String tag,\n    Color tagColor,\n  ) {\n    return Padding(',
    'Widget _buildHotActivityItem(\n    int rank,\n    String title,\n    String tag,\n    Color tagColor,\n    {VoidCallback? onTap}\n  ) {\n    return InkWell(\n      onTap: onTap,\n      child: Padding(',
  );

  // Close the InkWell
  content = content.replaceFirst(
    '        ],\n      ),\n    );\n  }\n\n  Widget _buildPostCard',
    '        ],\n      ),\n    ),\n    );\n  }\n\n  Widget _buildPostCard',
  );

  file.writeAsStringSync(content);
}
