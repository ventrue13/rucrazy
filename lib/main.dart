import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'page/home.dart';
import 'page/chat.dart';
import 'page/explore.dart';
import 'page/profile.dart';
import 'page/treehole.dart';
import 'page/login.dart';
import 'services/auth.dart';
import 'page/onboarding.dart';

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
    bool supabaseReady() {
      try {
        final _ = Supabase.instance;
        return true;
      } catch (_) {
        return false;
      }
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'sans-serif',
      ),
      home: supabaseReady()
          ? StreamBuilder<AuthState>(
              stream: supabase.auth.onAuthStateChange,
              builder: (context, snapshot) {
                if (snapshot.data?.session != null) {
                  return const MainNavigation();
                }
                return const LoginPage();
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

  bool _profileChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_profileChecked) {
        _checkProfileCompletion();
      }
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

      if (!completed) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingPage()),
        );
        if (result == true) {
          setState(() {
            _profileChecked = true;
          });
        }
      } else {
        setState(() {
          _profileChecked = true;
        });
      }
    } catch (e) {
      debugPrint('Profile check failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ChatPageState> chatKey = GlobalKey<ChatPageState>();

    final List<Widget> pages = [
      const HomePage(),
      const TreeholePage(), // 树洞
      const ExplorePage(), // 发现空间 (以前叫蜂鸟的地方)
      ChatPage(key: chatKey, initialActiveTab: 'private'), // 蛐蛐
      ProfilePage(onBack: () => setState(() => _selectedIndex = 0)), // 我
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade100, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() => _selectedIndex = index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey.shade400,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          showUnselectedLabels: true,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 28),
              activeIcon: Icon(Icons.home_filled, size: 28),
              label: '首页',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.remove_red_eye_outlined, size: 28),
              activeIcon: Icon(Icons.remove_red_eye, size: 28),
              label: '蜂鸟',
            ),
            BottomNavigationBarItem(
              icon: Container(
                margin: const EdgeInsets.only(top: 5),
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFF1C1C1E),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 24),
              ),
              label: '',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded, size: 24),
              activeIcon: Icon(Icons.chat_bubble_rounded, size: 24),
              label: '蛐蛐',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded, size: 28),
              activeIcon: Icon(Icons.person_rounded, size: 28),
              label: '我',
            ),
          ],
        ),
      ),
    );
  }
}
