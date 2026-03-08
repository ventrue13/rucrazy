import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/auth.dart';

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

  // ================= 逻辑层：邮箱登录 =================
  Future<void> _handleEmailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar("请输入邮箱和密码", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithPassword(email: email, password: password);
      // 登录成功后，Supabase 会更新 AuthState
      // main.dart 的 StreamBuilder 会自动感知并切换到主页
      // 这里只需要清理当前的 UI 状态（比如关闭键盘或弹窗）
      if (mounted) {
        // 如果是在弹窗里登录的，尝试关闭弹窗
        if (Navigator.canPop(context)) Navigator.pop(context);
      }
    } on AuthException catch (e) {
      _showSnackBar("登录失败: ${e.message}", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= 逻辑层：邮箱注册 =================
  Future<void> _handleEmailSignUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.length < 6) {
      _showSnackBar("邮箱不能为空且密码至少6位", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final res = await supabase.auth.signUp(email: email, password: password);

      if (mounted) {
        if (res.user != null) {
          _showSnackBar("注册成功！请登录以继续", Colors.green);
          _emailController.clear();
          _passwordController.clear();
          Navigator.pop(context); // 关闭注册 Sheet，回到登录主界面
        }
      }
    } on AuthException catch (e) {
      _showSnackBar("注册失败: ${e.message}", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
      await supabase.auth.verifyOTP(
        type: OtpType.sms,
        phone: phone,
        token: token,
      );
      // 验证成功，AuthState 改变，自动跳转主页
      if (mounted) {
        _otpController.clear();
        Navigator.pop(context); // 关闭验证码弹窗
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message, Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= UI层：各种弹窗 =================

  void _showPhoneSheet() {
    _showAuthSheet(
      title: "手机号登录/注册",
      subtitle: "验证即登录，未注册将自动创建账号",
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

  void _showEmailLoginSheet() {
    _showAuthSheet(
      title: "邮箱登录",
      subtitle: "请输入您的账号密码",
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
        _sheetButton("立即登录", _handleEmailLogin),
      ],
    );
  }

  void _showEmailSignUpSheet() {
    _showAuthSheet(
      title: "创建新账号",
      subtitle: "注册成功后请返回登录页登录",
      children: [
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: _inputDecoration("注册邮箱", Icons.email_outlined),
        ),
        const SizedBox(height: 15),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: _inputDecoration(
            "设置密码 (至少6位)",
            Icons.lock_reset_outlined,
          ),
        ),
        const SizedBox(height: 20),
        _sheetButton("完成注册", _handleEmailSignUp),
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
                  if (mounted) setDialogState(() => _isLoading = false);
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
            const SizedBox(height: 60),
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
            const SizedBox(height: 60),

            _buildMainButton(
              icon: Icons.phone_android_rounded,
              text: "手机号登录/注册",
              onTap: _showPhoneSheet,
              primary: true,
            ),
            _buildMainButton(
              icon: Icons.login_rounded,
              text: "邮箱账号登录",
              onTap: _showEmailLoginSheet,
            ),
            _buildMainButton(
              icon: Icons.person_add_alt_1_rounded,
              text: "还没有账号？去注册",
              onTap: _showEmailSignUpSheet,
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
    bool primary = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 55,
          decoration: BoxDecoration(
            color: primary
                ? const Color(0xFF6C63FF).withValues(alpha: 0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: primary
                  ? const Color(0xFF6C63FF).withValues(alpha: 0.3)
                  : Colors.black12,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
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
