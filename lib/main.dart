import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'page/home.dart';
import 'page/chat.dart';
import 'page/explore.dart';
import 'page/profile.dart';
import 'login.dart'; // 导入登录页
import 'module/chat/bot.dart';
import 'data.dart';
import 'page/profile_onboarding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mexfhfszeqhfcjzdwfgh.supabase.co',
    anonKey: 'sb_publishable_Vl9yDV9z7ymuCmBwfB4MLQ_kr1BfI8-',
  );

  runApp(const CrazyHubApp());
}

class CrazyHubApp extends StatelessWidget {
  const CrazyHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tests may pump this widget without running main(), so guard
    // against Supabase not being initialized yet. If Supabase isn't
    // ready, fall back to showing LoginPage to keep widget tests stable.
    bool supabaseReady() {
      try {
        // Accessing Supabase.instance throws if not initialized
        final _ = Supabase.instance;
        return true;
      } catch (_) {
        return false;
      }
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFDFDF5),
        fontFamily: 'sans-serif',
      ),
      home: supabaseReady()
          ? StreamBuilder<AuthState>(
              stream: supabase.auth.onAuthStateChange,
              builder: (context, snapshot) {
                if (snapshot.data?.session != null) {
                  return const MainNavigation(); // 已登录去首页
                }
                return const LoginPage(); // 未登录去登录页
              },
            )
          : const LoginPage(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // 页面初始化时检查资料完整度
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkProfileCompletion();
    });
  }

  Future<void> _checkProfileCompletion() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase
          .from('profiles')
          .select('profile_completed, username')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      final completed =
          profile != null && (profile['profile_completed'] == true);

      // 如果资料不全（profile_completed 不为 true），跳转到 ProfileOnboarding 页面
      if (!completed) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ProfileOnboardingPage(),
          ),
        );
      }
    } catch (e) {
      debugPrint('Profile check failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ChatPageState> chatKey = GlobalKey<ChatPageState>();

    final List<Widget> pages = [
      HomePage(
        onOpenTreehole: () {
          setState(() => _selectedIndex = 2);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            chatKey.currentState?.activateTab('feed');
          });
        },
      ),
      const HealingSpacePage(),
      ChatPage(key: chatKey, initialActiveTab: 'private'),
      ProfilePage(onBack: () => setState(() => _selectedIndex = 0)),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            height: 65,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(35),
              // boxShadow: const [
              //   BoxShadow(
              //     color: Colors.black26,
              //     blurRadius: 10,
              //     offset: Offset(0, 5),
              //   ),
              // ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_rounded, "主页", 0),
                _buildNavItem(Icons.sentiment_satisfied_alt_rounded, "发现", 1),
                const SizedBox(width: 60),
                _buildNavItem(Icons.chat_bubble_outline_rounded, "拉呱", 2),
                _buildNavItem(Icons.person_outline_rounded, "我的", 3),
              ],
            ),
          ),
          Positioned(
            bottom: 25,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatBotPage()),
                );
              },
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  // boxShadow: const [
                  //   BoxShadow(
                  //     color: Colors.black45,
                  //     blurRadius: 15,
                  //     offset: Offset(0, 8),
                  //   ),
                  // ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFFFDE047) : Colors.white,
              size: 26,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFFFDE047) : Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= 移到这里的资料完善界面 =================

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSubmitting = false;

  String _username = '';
  String _gender = 'other';
  String _bio = '';

  Future<void> _submitProfile() async {
    if (_username.isEmpty) return;
    setState(() => _isSubmitting = true);

    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        await supabase
            .from('profiles')
            .update({
              'username': _username,
              'gender': _gender,
              'bio': _bio,
              'level': 1,
              'settings': {"sound": true, "theme": "light"},
            })
            .eq('id', user.id);

        // 资料更新完毕，关闭当前页面，回到 MainNavigation
        if (mounted) Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint("Error updating profile: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("提交失败: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 拦截返回键，强制用户完成资料
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDFDF5),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false, // 隐藏默认返回箭头
          title: const Text("完善资料", style: TextStyle(color: Colors.black)),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: LinearProgressIndicator(
                  value: (_currentPage + 1) / 3,
                  backgroundColor: Colors.black12,
                  color: const Color(0xFF6C63FF),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (v) => setState(() => _currentPage = v),
                  children: [
                    _buildStep(
                      title: "怎么称呼你？",
                      child: TextField(
                        onChanged: (v) => _username = v,
                        decoration: InputDecoration(
                          hintText: "输入昵称",
                          filled: true,
                          fillColor: Colors.black.withValues(alpha: 0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      onNext: () => _username.isNotEmpty
                          ? _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.ease,
                            )
                          : null,
                    ),
                    _buildStep(
                      title: "你的性别是？",
                      child: RadioGroup(
                        groupValue: _gender,
                        onChanged: (v) => setState(() => _gender = v!),
                        child: Column(
                          children: ['male', 'female', 'other']
                              .map(
                                (g) => RadioListTile<String>(
                                  title: Text(
                                    g == 'male'
                                        ? '男'
                                        : (g == 'female' ? '女' : '保密'),
                                  ),
                                  value: g,
                                  activeColor: const Color(0xFF6C63FF),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      onNext: () => _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      ),
                    ),
                    _buildStep(
                      title: "介绍一下自己吧",
                      child: TextField(
                        onChanged: (v) => _bio = v,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: "个性签名...",
                          filled: true,
                          fillColor: Colors.black.withValues(alpha: 0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      onNext: _submitProfile,
                      isLast: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep({
    required String title,
    required Widget child,
    required VoidCallback onNext,
    bool isLast = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          child,
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      isLast ? "开启探索" : "下一步",
                      style: const TextStyle(color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
