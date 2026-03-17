import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/auth.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _contentController = TextEditingController();
  final _titleController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String selectedTag = "日常分享";
  final List<String> tags = ["日常分享", "求助", "专业发疯", "温和吐槽", "碎碎念", "干饭"];

  bool isAnonymous = false;
  bool _isSubmitting = false;

  List<XFile> _selectedImages = [];
  XFile? _selectedVideo;
  String? _location;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          // 切换模式时清理不属于该模式的媒体
          if (_tabController.index == 0) {
            _selectedVideo = null;
          } else {
            _selectedImages = [];
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _contentController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (_selectedImages.length >= 9) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("最多选择9张图片")));
      return;
    }
    final List<XFile> images = await _picker.pickMultiImage(imageQuality: 80);
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
        if (_selectedImages.length > 9) {
          _selectedImages = _selectedImages.sublist(0, 9);
        }
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        _selectedVideo = video;
      });
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  void _removeVideo() {
    setState(() => _selectedVideo = null);
  }

  Future<String?> _uploadVideo() async {
    if (_selectedVideo == null) return null;
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return null;
    try {
      final ext = _selectedVideo!.name.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_video.$ext';
      final path = '$userId/$fileName';
      final bytes = await _selectedVideo!.readAsBytes();
      await supabase.storage.from('post_videos').uploadBinary(path, bytes);
      return supabase.storage.from('post_videos').getPublicUrl(path);
    } catch (e) {
      debugPrint('Video upload failed: $e');
      return null;
    }
  }

  Future<List<String>> _uploadImages() async {
    List<String> urls = [];
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return urls;
    for (var xFile in _selectedImages) {
      try {
        final ext = xFile.name.split('.').last;
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${urls.length}.$ext';
        final path = '$userId/$fileName';
        final bytes = await xFile.readAsBytes();
        await supabase.storage.from('post_images').uploadBinary(path, bytes);
        final publicUrl = supabase.storage
            .from('post_images')
            .getPublicUrl(path);
        urls.add(publicUrl);
      } catch (e) {
        debugPrint('Image upload failed: $e');
      }
    }
    return urls;
  }

  Future<void> _handlePublish() async {
    final isVideoMode = _tabController.index == 1;
    final content = isVideoMode
        ? _titleController.text.trim()
        : _contentController.text.trim();

    if (isVideoMode && _selectedVideo == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("请选择视频")));
      return;
    }
    if (!isVideoMode && content.isEmpty && _selectedImages.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("内容不能为空")));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final userId = supabase.auth.currentUser?.id;
      List<String> imageUrls = [];
      String? videoUrl;

      if (isVideoMode) {
        videoUrl = await _uploadVideo();
      } else {
        imageUrls = await _uploadImages();
      }

      await supabase.from('post_main').insert({
        'user_id': userId,
        'content': content,
        'tag': isVideoMode
            ? 'video'
            : (_location != null ? 'nearby' : selectedTag),
        'is_anonymous': isAnonymous,
        'images': imageUrls.isEmpty ? null : imageUrls,
        'video_url': videoUrl,
        'like_count': 0,
        'comment_count': 0,
      });

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Error publishing post: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("发布失败: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.amber,
          indicatorSize: TabBarIndicatorSize.label,
          dividerColor: Colors.transparent,
          isScrollable: true,
          tabs: const [
            Tab(text: "图文"),
            Tab(text: "视频"),
          ],
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _handlePublish,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    "发布",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildImagePostUI(), _buildVideoPostUI()],
      ),
      bottomNavigationBar: _buildBottomToolbar(),
    );
  }

  Widget _buildImagePostUI() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageGrid(),
          const SizedBox(height: 20),
          TextField(
            controller: _contentController,
            maxLines: null,
            minLines: 8,
            decoration: const InputDecoration(
              hintText: "分享你的心情 or 故事...",
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
          const Divider(),
          _buildTagSelector(),
        ],
      ),
    );
  }

  Widget _buildVideoPostUI() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVideoPicker(),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            maxLines: 2,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: "给视频起个亮眼的标题吧...",
              border: InputBorder.none,
              hintStyle: TextStyle(
                color: Colors.grey,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(),
          const Text(
            "视频模式下将自动分类为“视频”板块",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _selectedImages.length < 9 ? _selectedImages.length + 1 : 9,
      itemBuilder: (context, index) {
        if (index == _selectedImages.length) {
          return GestureDetector(
            onTap: _pickImages,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.add_a_photo_outlined,
                color: Colors.grey,
                size: 32,
              ),
            ),
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: kIsWeb
                  ? Image.network(
                      _selectedImages[index].path,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      io.File(_selectedImages[index].path),
                      fit: BoxFit.cover,
                    ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _removeImage(index),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVideoPicker() {
    if (_selectedVideo != null) {
      return Stack(
        children: [
          Container(
            height: 240,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(
                Icons.play_circle_outline,
                size: 64,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: _removeVideo,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      );
    }
    return GestureDetector(
      onTap: _pickVideo,
      child: Container(
        height: 240,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.video_library_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text("点击上传视频", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildTagSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "添加标签",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: tags.map((tag) {
            final isSelected = selectedTag == tag;
            return GestureDetector(
              onTap: () => setState(() => selectedTag = tag),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.amber[100] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.amber : Colors.transparent,
                  ),
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    color: isSelected ? Colors.amber[900] : Colors.black87,
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBottomToolbar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () =>
                setState(() => _location = _location == null ? "西安交通大学" : null),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _location != null ? Colors.blue[50] : Colors.grey[50],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 14,
                    color: _location != null ? Colors.blue : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _location ?? "添加地点",
                    style: TextStyle(
                      fontSize: 12,
                      color: _location != null ? Colors.blue : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          const Text(
            "匿名发布",
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Switch(
            value: isAnonymous,
            activeThumbColor: Colors.amber,
            onChanged: (v) => setState(() => isAnonymous = v),
          ),
        ],
      ),
    );
  }
}
