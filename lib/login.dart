import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _isLoading = false;

  // --- 通用工具：显示提示 ---
  void _showSnackBar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ================= 逻辑层：邮箱登录/自动注册 =================
  Future<void> _handleEmailAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar("请输入邮箱和密码", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      if (e.message.contains("Invalid login credentials")) {
        try {
          await supabase.auth.signUp(email: email, password: password);
          _showSnackBar("注册成功并已登录", Colors.green);
        } on AuthException catch (signUpError) {
          _showSnackBar("认证失败: ${signUpError.message}", Colors.red);
        }
      } else {
        _showSnackBar(e.message, Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        if (supabase.auth.currentSession != null) Navigator.of(context).pop();
      }
    }
  }

  // ================= 逻辑层：手机号 OTP =================

  String _formatPhone(String phone) {
    if (!phone.startsWith('+')) return '+86$phone';
    return phone;
  }

  Future<void> _handleSendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnackBar("请输入手机号", Colors.orange);
      return;
    }

    final formattedPhone = _formatPhone(phone);
    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithOtp(phone: formattedPhone);
      if (mounted) {
        Navigator.pop(context);
        _showVerifyDialog(formattedPhone);
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message, Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerifyOtp(String phone) async {
    final token = _otpController.text.trim();
    if (token.length < 4) return;

    setState(() => _isLoading = true);
    try {
      final AuthResponse res = await supabase.auth.verifyOTP(
        type: OtpType.sms,
        phone: phone,
        token: token,
      );

      if (mounted && res.user != null) {
        _otpController.clear();
        Navigator.pop(context); // 关闭验证码对话框

        // 检查用户是否需要完善资料
        final profile = await supabase
            .from('profiles')
            .select('username')
            .eq('id', res.user!.id)
            .maybeSingle();

        // 如果没有昵称，视为新用户，进入资料完善流程
        if (profile == null || profile['username'] == null) {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const OnboardingView()),
            );
          }
        }
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message, Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= UI层：交互组件 =================

  void _showPhoneSheet() {
    _showAuthSheet(
      title: "手机号登录",
      subtitle: "验证后自动注册新账号",
      children: [
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: _inputDecoration("手机号 (不含+86)", Icons.phone_iphone),
        ),
        const SizedBox(height: 20),
        _sheetButton("获取验证码", _handleSendOtp),
      ],
    );
  }

  void _showEmailSheet() {
    _showAuthSheet(
      title: "邮箱登录",
      subtitle: "未注册邮箱将自动创建账号",
      children: [
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: _inputDecoration("邮箱地址", Icons.email_outlined),
        ),
        const SizedBox(height: 15),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: _inputDecoration("密码", Icons.lock_outline),
        ),
        const SizedBox(height: 20),
        _sheetButton("登录 / 注册", _handleEmailAuth),
      ],
    );
  }

  void _showVerifyDialog(String phone) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text("输入验证码"),
            content: TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              autofocus: true,
              style: const TextStyle(letterSpacing: 8, fontSize: 24),
              decoration: const InputDecoration(hintText: "******"),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("取消"),
              ),
              ElevatedButton(
                onPressed: () async {
                  setDialogState(() => _isLoading = true);
                  await _handleVerifyOtp(phone);
                  setDialogState(() => _isLoading = false);
                },
                child: const Text("验证"),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAuthSheet({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 30,
          right: 30,
          top: 30,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 30),
            ...children,
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
      filled: true,
      fillColor: const Color(0xFFF5F5F5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _sheetButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFDED),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 80),
            const Icon(
              Icons.favorite_rounded,
              size: 80,
              color: Color(0xFF6C63FF),
            ),
            const SizedBox(height: 20),
            const Text(
              "CRAZY HUB",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 80),
            _buildMainButton(
              icon: Icons.phone_android_rounded,
              text: "手机验证码登录",
              onTap: _showPhoneSheet,
            ),
            _buildMainButton(
              icon: Icons.email_rounded,
              text: "邮箱密码登录",
              onTap: _showEmailSheet,
            ),
            const Spacer(),
            const Text(
              "继续操作即视为同意《用户协议》与《隐私政策》",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMainButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF6C63FF)),
              const SizedBox(width: 15),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= 新用户资料完善界面 =================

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
        // 更新 profiles 表项
        await supabase
            .from('profiles')
            .update({
              'username': _username,
              'gender': _gender,
              'bio': _bio,
              'level': 1, // 初始等级
              'points': 0, // 初始积分
              'settings': {"sound": true, "theme": "light"}, // 初始配置
            })
            .eq('id', user.id);

        if (mounted) Navigator.of(context).pop(); // 返回主页导航
      }
    } catch (e) {
      debugPrint("Error updating profile: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDF5),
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
                        fillColor: Colors.black.withOpacity(0.05),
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
                    child: Column(
                      children: ['male', 'female', 'other']
                          .map(
                            (g) => RadioListTile<String>(
                              title: Text(
                                g == 'male'
                                    ? '男'
                                    : (g == 'female' ? '女' : '不便透漏'),
                              ),
                              value: g,
                              groupValue: _gender,
                              onChanged: (v) => setState(() => _gender = v!),
                            ),
                          )
                          .toList(),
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
                        fillColor: Colors.black.withOpacity(0.05),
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
