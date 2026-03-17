import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/auth.dart';
import '../../widgets/crazy_ui.dart';

/// 首页打卡模块
class CheckInModule extends StatefulWidget {
  final VoidCallback onCheckInSuccess;
  const CheckInModule({super.key, required this.onCheckInSuccess});

  @override
  State<CheckInModule> createState() => CheckInModuleState();
}

class CheckInModuleState extends State<CheckInModule> {
  final List<String> _tags = ["蜂了", "没蜂", "已蜂勿扰", "待蜂", "自定义"];
  final List<String> _selectedTags = [];
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _customTagController = TextEditingController();
  String? _imageUrl; // 存储上传后的图片 URL
  XFile? _selectedXFile; // 本地选择的图片文件 (兼容 Web)
  bool _hasCheckedInToday = false;
  List<Map<String, dynamic>> _todayCheckIns = [];
  bool _isLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _checkTodayStatus();
  }

  Future<void> _checkTodayStatus() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final today = DateTime.now().toIso8601String().split('T')[0];
    final data = await supabase
        .from('check_ins')
        .select()
        .eq('user_id', userId)
        .eq('check_in_date', today)
        .order('created_at', ascending: false);

    if (mounted) {
      setState(() {
        _todayCheckIns = List<Map<String, dynamic>>.from(data);
        _hasCheckedInToday = _todayCheckIns.isNotEmpty;

        // 记忆逻辑：如果今天已经打过卡，默认显示上次的内容
        if (_hasCheckedInToday) {
          final last = _todayCheckIns.first;
          final List tags = last['tag'] ?? [];
          _selectedTags.clear();

          bool hasCustomInLast = false;
          for (var t in tags) {
            if (_tags.contains(t)) {
              _selectedTags.add(t.toString());
            } else {
              hasCustomInLast = true;
              _customTagController.text = t.toString();
            }
          }
          if (hasCustomInLast) {
            _selectedTags.add("自定义");
          }

          _reasonController.text = last['reason'] ?? "";
          final List images = last['images'] ?? [];
          if (images.isNotEmpty) {
            _imageUrl = images.first.toString();
          }
        }

        _isLoading = false;
      });
    }
  }

  Future<void> _showImagePicker(
    BuildContext context,
    StateSetter setModalState,
  ) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, setModalState);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, setModalState);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source, StateSetter setModalState) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1024,
    );

    if (image != null) {
      setModalState(() {
        _selectedXFile = image;
        _imageUrl = null; // 清除旧的 URL，优先显示新选的图片
      });
    }
  }

  Future<String?> _uploadImage(XFile xFile) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String path = '$userId/$fileName';

    try {
      final bytes = await xFile.readAsBytes();
      await supabase.storage
          .from('check_ins')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
      final String publicUrl = supabase.storage
          .from('check_ins')
          .getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      debugPrint('Upload failed: $e');
      return null;
    }
  }

  Future<void> _submitCheckIn() async {
    // 如果没有选择标签且没有自定义标签，且没有图片，则不提交
    if (_selectedTags.isEmpty &&
        _customTagController.text.isEmpty &&
        _selectedXFile == null &&
        _imageUrl == null) {
      return;
    }

    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    setState(() => _isUploading = true);

    try {
      String? finalImageUrl = _imageUrl;
      if (_selectedXFile != null) {
        finalImageUrl = await _uploadImage(_selectedXFile!);
      }

      final List<String> tags = _selectedTags.where((t) => t != "自定义").toList();
      if (_selectedTags.contains("自定义") &&
          _customTagController.text.isNotEmpty) {
        tags.add(_customTagController.text.trim());
      }

      // 每次打卡固定分值
      const int crazyValue = 10;

      await supabase.from('check_ins').insert({
        'user_id': userId,
        'tag': tags,
        'reason': _reasonController.text,
        'crazy_value': crazyValue,
        'images': finalImageUrl != null ? [finalImageUrl] : [],
      });

      if (mounted) {
        setState(() {
          _isUploading = false;
          _hasCheckedInToday = true;
          _selectedTags.clear();
          _reasonController.clear();
          _customTagController.clear();
          _imageUrl = null;
          _selectedXFile = null;
        });
        await _checkTodayStatus();
        widget.onCheckInSuccess();
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      debugPrint('Check-in failed: $e');
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("打卡失败: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return _buildCheckInCard();
  }

  Widget _buildCheckInCard() {
    return CrazyCard(
      padding: const EdgeInsets.all(24),
      color: const Color(0xFF1C1C1E),
      onTap: () => showCheckInDialog(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "今天，您蜂了么？",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _hasCheckedInToday
                        ? "今日已打卡 ${_todayCheckIns.length} 次，点击继续发疯"
                        : "点击此处快速打卡，分享你的精神状态",
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.amber,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.black),
              ),
            ],
          ),
          if (_hasCheckedInToday) ...[
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _todayCheckIns.expand((checkIn) {
                  final List tags = checkIn['tag'] ?? [];
                  final List images = checkIn['images'] ?? [];
                  return [
                    ...tags.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CrazyBadge(
                          label: t.toString(),
                          color: Colors.amber,
                        ),
                      ),
                    ),
                    ...images.map(
                      (img) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            img,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ];
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void showCheckInDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 30,
            top: 20,
            left: 20,
            right: 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "分享你的精神状态",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  children: _tags
                      .map(
                        (tag) => ChoiceChip(
                          label: Text(tag),
                          selected: _selectedTags.contains(tag),
                          onSelected: (selected) {
                            setModalState(() {
                              _selectedTags.clear();
                              if (selected) {
                                _selectedTags.add(tag);
                              }
                            });
                          },
                          selectedColor: Colors.amber,
                          backgroundColor: Colors.grey.shade100,
                          labelStyle: TextStyle(
                            color: _selectedTags.contains(tag)
                                ? Colors.black
                                : Colors.grey.shade600,
                          ),
                        ),
                      )
                      .toList(),
                ),
                if (_selectedTags.contains("自定义")) ...[
                  const SizedBox(height: 15),
                  TextField(
                    controller: _customTagController,
                    decoration: InputDecoration(
                      hintText: "自定义标签 (如: 俺不中嘞)",
                      prefixIcon: const Icon(Icons.tag, size: 20),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                TextField(
                  controller: _reasonController,
                  decoration: InputDecoration(
                    hintText: "发疯理由...",
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                const Text(
                  "上传图片",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (_selectedXFile != null || _imageUrl != null)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _selectedXFile != null
                                ? (kIsWeb
                                      ? Image.network(
                                          _selectedXFile!.path,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          io.File(_selectedXFile!.path),
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ))
                                : Image.network(
                                    _imageUrl!,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: GestureDetector(
                              onTap: () => setModalState(() {
                                _selectedXFile = null;
                                _imageUrl = null;
                              }),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      GestureDetector(
                        onTap: () => _showImagePicker(context, setModalState),
                        child: _buildImagePickerButton(),
                      ),
                  ],
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isUploading ? null : _submitCheckIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isUploading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            "确认打卡",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerButton() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: const Center(child: Icon(Icons.add, color: Colors.grey, size: 32)),
    );
  }
}
