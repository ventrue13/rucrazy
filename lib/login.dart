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
      // 1. 尝试登录
      debugPrint("登录中");
      await supabase.auth.signInWithPassword(email: email, password: password);
      debugPrint("登录成功");
    } on AuthException catch (e) {
      // 2. 如果登录失败（通常是账号不存在），则尝试注册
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
        if (supabase.auth.currentSession != null) Navigator.pop(context);
      }
    }
  }

  // ================= 逻辑层：手机号 OTP =================
  Future<void> _handleSendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnackBar("请输入手机号", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithOtp(phone: phone);
      if (mounted) {
        Navigator.pop(context); // 关闭手机输入底栏
        _showVerifyDialog(phone); // 弹出验证码输入框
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
      await supabase.auth.verifyOTP(
        type: OtpType.sms,
        phone: phone,
        token: token,
      );
      if (mounted) Navigator.pop(context);
    } on AuthException catch (e) {
      _showSnackBar(e.message, Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= UI层：弹窗交互 =================

  // 手机号输入底栏
  void _showPhoneSheet() {
    _showAuthSheet(
      title: "手机号登录",
      subtitle: "验证后自动注册新账号",
      children: [
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: _inputDecoration("手机号 (如 +86156...)", Icons.phone_iphone),
        ),
        const SizedBox(height: 20),
        _sheetButton("获取验证码", _handleSendOtp),
      ],
    );
  }

  // 邮箱输入底栏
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

  // 验证码对话框
  void _showVerifyDialog(String phone) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("输入验证码"),
        content: TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(letterSpacing: 8, fontSize: 20),
          decoration: const InputDecoration(hintText: "******"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("取消"),
          ),
          ElevatedButton(
            onPressed: () => _handleVerifyOtp(phone),
            child: const Text("验证"),
          ),
        ],
      ),
    );
  }

  // --- UI 组件封装 ---

  void _showAuthSheet({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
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
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 25),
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
      prefixIcon: Icon(icon),
      contentPadding: const EdgeInsets.symmetric(vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget _sheetButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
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
            // Logo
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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "继续操作即视为同意《用户协议》与《隐私政策》",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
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
        borderRadius: BorderRadius.circular(15),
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
