// lib/page/profile_onboarding.dart
import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../utils/zodiac.dart';
import '../data.dart';

class ProfileOnboardingPage extends StatefulWidget {
  const ProfileOnboardingPage({super.key});

  @override
  State<ProfileOnboardingPage> createState() => _ProfileOnboardingPageState();
}

class _ProfileOnboardingPageState extends State<ProfileOnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  File? _avatarFile;
  String _gender = 'male';
  DateTime? _birthday;
  String? _province;
  String? _city;
  bool _loading = false;

  Map<String, List<String>> _provinceCity = {};

  @override
  void initState() {
    super.initState();
    _loadRegionAsset();
  }

  Future<void> _loadRegionAsset() async {
    try {
      final raw = await rootBundle.loadString('assets/china_regions.json');
      final List<dynamic> list = json.decode(raw) as List<dynamic>;
      final Map<String, List<String>> map = {};
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          final province = item['province'] as String?;
          final cities = (item['cities'] as List<dynamic>?)
              ?.whereType<String>()
              .toList();
          if (province != null && cities != null) {
            map[province] = cities;
          }
        }
      }
      if (mounted) {
        setState(() => _provinceCity = map);
      }
    } catch (e) {
      debugPrint('Failed to load region asset: $e');
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (xfile == null) {
      return;
    }
    // Skip cropping to avoid web plugin issues; use picked file directly.
    setState(() {
      _avatarFile = File(xfile.path);
    });
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final initial = DateTime(now.year - 18, now.month, now.day);
    final first = DateTime(1900);
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? initial,
      firstDate: first,
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _birthday = picked);
    }
  }

  Future<void> _pickProvinceCity() async {
    if (_provinceCity.isEmpty) {
      // fallback to hardcoded if asset not loaded yet
      _provinceCity = {
        '北京市': ['北京市'],
        '上海市': ['上海市'],
        '广东省': ['广州市', '深圳市', '珠海市'],
        '浙江省': ['杭州市', '宁波市'],
      };
    }

    String? selProvince = _province ?? _provinceCity.keys.first;
    String? selCity = _city ?? _provinceCity[selProvince]!.first;

    await showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setLocal) {
            return SizedBox(
              height: 320,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('取消'),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _province = selProvince;
                              _city = selCity;
                            });
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('确认'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: ListView(
                            children: _provinceCity.keys.map((p) {
                              final selected = p == selProvince;
                              return ListTile(
                                title: Text(p),
                                selected: selected,
                                onTap: () {
                                  setLocal(() {
                                    selProvince = p;
                                    final list = _provinceCity[p]!;
                                    selCity = list.isNotEmpty
                                        ? list.first
                                        : null;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            children: (_provinceCity[selProvince] ?? []).map((
                              c,
                            ) {
                              final selected = c == selCity;
                              return ListTile(
                                title: Text(c),
                                selected: selected,
                                onTap: () {
                                  setLocal(() => selCity = c);
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_province == null || _city == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请选择所在地区')));
      return;
    }
    setState(() => _loading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('未登录');
      final userId = user.id;
      String? avatarUrl;
      if (_avatarFile != null) {
        final path =
            'avatars/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
        final fileBytes = await _avatarFile!.readAsBytes();
        await supabase.storage.from('avatars').uploadBinary(path, fileBytes);
        final publicRes = supabase.storage.from('avatars').getPublicUrl(path);
        avatarUrl = publicRes;
      }

      final zodiac = _birthday != null ? zodiacFromBirthday(_birthday!) : null;
      final birthdayStr = _birthday != null
          ? DateFormat('yyyy-MM-dd').format(_birthday!)
          : null;

      final updates = {
        'username': _usernameController.text.trim(),
        'avatar_url': avatarUrl,
        'gender': _gender,
        'birthday': birthdayStr,
        'zodiac': zodiac,
        'province': _province,
        'city': _city,
        'profile_completed': true,
      };

      await supabase.from('profiles').update(updates).eq('id', userId);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Profile onboarding failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('保存失败：$e')));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _avatarFile != null
        ? Image.file(_avatarFile!, fit: BoxFit.cover)
        : const Icon(Icons.person, size: 48);
    return Scaffold(
      appBar: AppBar(title: const Text('完善资料')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Center(
                  child: InkWell(
                    onTap: _pickAvatar,
                    child: CircleAvatar(
                      radius: 48,
                      child: ClipOval(
                        child: SizedBox(width: 96, height: 96, child: avatar),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: '显示名称',
                    hintText: '请输入用户名',
                  ),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return '请输入用户名';
                    if (t.length < 2 || t.length > 20) return '用户名需 2-20 字';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('性别：'),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('男'),
                      selected: _gender == 'male',
                      onSelected: (s) => setState(() => _gender = 'male'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('女'),
                      selected: _gender == 'female',
                      onSelected: (s) => setState(() => _gender = 'female'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('其他'),
                      selected: _gender == 'other',
                      onSelected: (s) => setState(() => _gender = 'other'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('生日'),
                  subtitle: Text(
                    _birthday != null
                        ? DateFormat.yMMMMd().format(_birthday!)
                        : '未选择',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _pickBirthday,
                  ),
                ),
                if (_birthday != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 12),
                    child: Text('星座：${zodiacFromBirthday(_birthday!)}'),
                  ),
                ListTile(
                  title: const Text('所在地区'),
                  subtitle: Text(
                    _province != null && _city != null
                        ? '$_province / $_city'
                        : '请选择省 / 市',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.location_on),
                    onPressed: _pickProvinceCity,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : const Text('保存并继续'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
