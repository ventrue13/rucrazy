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

class _PostPageState extends State<PostPage> {
  final _contentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String selectedTag = "日常分享";
  final List<String> tags = ["日常分享", "求助", "专业发疯", "温和吐槽", "碎碎念", "干饭"];

  bool isAnonymous = false;
  bool _isSubmitting = false;

  List<XFile> _selectedImages = [];
  String? _location;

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

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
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

        // Read as bytes for web compatibility
        final bytes = await xFile.readAsBytes();
        await supabase.storage.from('post_images').uploadBinary(path, bytes);

        final publicUrl = supabase.storage
            .from('post_images')
            .getPublicUrl(path);
        urls.add(publicUrl);
      } catch (e) {
        debugPrint('Image upload failed: $e');
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("图片上传失败: $e")));
        }
      }
    }
    return urls;
  }

  Future<void> _handlePublish() async {
    final content = _contentController.text.trim();
    if (content.isEmpty && _selectedImages.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("内容不能为空")));
      return;
    }
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final userId = supabase.auth.currentUser?.id;

      // 先上传图片
      List<String> imageUrls = [];
      if (_selectedImages.isNotEmpty) {
        imageUrls = await _uploadImages();
      }

      // post_main schema uses `images` column (text array). Use that.
      await supabase.from('post_main').insert({
        'user_id': userId,
        'content': content,
        'tag': selectedTag,
        'is_anonymous': isAnonymous,
        'images': imageUrls.isEmpty ? null : imageUrls,
        'like_count': 0,
        'comment_count': 0,
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint("Error publishing post: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("发布失败: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "振翅",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _handlePublish,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "发布",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputArea(),
                  const SizedBox(height: 20),
                  _buildImageGrid(),
                  const SizedBox(height: 30),
                  const Text(
                    "选择标签",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildTagSelector(),
                ],
              ),
            ),
          ),
          _buildBottomToolBar(),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return TextField(
      controller: _contentController,
      maxLines: null,
      minLines: 5,
      maxLength: 500,
      style: const TextStyle(fontSize: 16, height: 1.5),
      decoration: const InputDecoration(
        hintText: "此刻尽情输出...",
        hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
        border: InputBorder.none,
        counterStyle: TextStyle(color: Colors.grey),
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
          // 添加按钮
          return GestureDetector(
            onTap: _pickImages,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.add_photo_alternate_outlined,
                size: 32,
                color: Colors.grey,
              ),
            ),
          );
        }

        // 图片预览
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
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTagSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: tags.map((tag) {
        bool isSelected = selectedTag == tag;
        return GestureDetector(
          onTap: () => setState(() => selectedTag = tag),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE0F2FE)
                  : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tag,
              style: TextStyle(
                color: isSelected ? Colors.blue : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomToolBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Row(
        children: [
          // 位置选择 (Mock)
          GestureDetector(
            onTap: () {
              setState(() => _location = _location == null ? "西安交通大学" : null);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _location != null
                    ? const Color(0xFFE0F2FE)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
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
                    _location ?? "你在哪里？",
                    style: TextStyle(
                      fontSize: 12,
                      color: _location != null ? Colors.blue : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          // 匿名开关
          Row(
            children: [
              Text(
                "匿名",
                style: TextStyle(
                  fontSize: 14,
                  color: isAnonymous ? Colors.black : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 24,
                child: Switch(
                  value: isAnonymous,
                  activeTrackColor: Colors.black,
                  activeThumbColor: Colors.white,
                  onChanged: (v) => setState(() => isAnonymous = v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
