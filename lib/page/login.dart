import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth.dart';
import '../widgets/crazy_ui.dart';

/// LoginPage: 处理用户登录与注册，支持邮箱与手机号验证码 (OTP)
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 控制器
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  // 状态变量
  bool _isLoading = false;
  bool _showOtpField = false;
  int _countdown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  /// 启动验证码倒计时
  void _startTimer() {
    _countdown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        _timer?.cancel();
      }
    });
  }

  /// 显示通用的提示信息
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

  // ================= 逻辑层：邮箱登录/注册 =================

  /// 处理邮箱登录逻辑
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
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
      }
    } on AuthException catch (e) {
      _showSnackBar("登录失败: ${e.message}", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// 处理邮箱注册逻辑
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
          Navigator.pop(context);
        }
      }
    } on AuthException catch (e) {
      _showSnackBar("注册失败: ${e.message}", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= 逻辑层：手机号 OTP =================

  /// 格式化手机号 (默认添加 +86)
  String _formatPhone(String phone) {
    if (!phone.startsWith('+')) return '+86$phone';
    return phone;
  }

  /// 处理发送验证码逻辑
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
        setState(() {
          _showOtpField = true;
          _startTimer();
        });
        _showSnackBar("验证码已发送", Colors.green);
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message, Colors.red);
      debugPrint("OTP发送失败: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// 处理校验验证码逻辑
  Future<void> _handleVerifyOtp() async {
    final phone = _phoneController.text.trim();
    final token = _otpController.text.trim();
    if (phone.isEmpty || token.isEmpty) return;

    final formattedPhone = _formatPhone(phone);
    setState(() => _isLoading = true);
    try {
      await supabase.auth.verifyOTP(
        type: OtpType.sms,
        phone: formattedPhone,
        token: token,
      );
      if (mounted) {
        _otpController.clear();
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message, Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= UI层：各种表单弹窗 =================

  /// 显示邮箱登录底栏
  void _showEmailLoginSheet() {
    _showAuthSheet(
      title: "邮箱登录",
      subtitle: "请输入您的账号密码",
      children: [
        _buildTextField(
          controller: _emailController,
          hint: "邮箱地址",
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 15),
        _buildTextField(
          controller: _passwordController,
          hint: "密码",
          icon: Icons.lock_outline,
          obscureText: true,
        ),
        const SizedBox(height: 25),
        _buildActionButton("立即登录", _handleEmailLogin),
        const SizedBox(height: 15),
        Center(
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showEmailSignUpSheet();
            },
            child: const Text(
              "还没有账号？去注册",
              style: TextStyle(color: Color(0xFF6C63FF)),
            ),
          ),
        ),
      ],
    );
  }

  /// 显示邮箱注册底栏
  void _showEmailSignUpSheet() {
    _showAuthSheet(
      title: "创建新账号",
      subtitle: "注册成功后请返回登录页登录",
      children: [
        _buildTextField(
          controller: _emailController,
          hint: "注册邮箱",
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 15),
        _buildTextField(
          controller: _passwordController,
          hint: "设置密码 (至少6位)",
          icon: Icons.lock_reset_outlined,
          obscureText: true,
        ),
        const SizedBox(height: 25),
        _buildActionButton("完成注册", _handleEmailSignUp),
      ],
    );
  }

  /// 通用的底部表单容器
  void _showAuthSheet({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 30,
          left: 20,
          right: 20,
          top: 30,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFF9FAFB),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
            const SizedBox(height: 30),
            ...children,
          ],
        ),
      ),
    );
  }

  /// 构建文本输入框
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffix,
  }) {
    return CrazyCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: Colors.white,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 15),
          prefixIcon: Icon(icon, color: const Color(0xFF6C63FF), size: 20),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: suffix,
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  /// 构建主操作按钮
  Widget _buildActionButton(String text, VoidCallback? onPressed) {
    return CrazyButton(
      onTap: _isLoading || onPressed == null ? () {} : onPressed,
      color: const Color(0xFF6C63FF),
      padding: 16,
      child: Center(
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              // 顶部品牌 Logo
              const Center(
                child: CrazyAvatar(
                  fallbackText: "M",
                  size: 80,
                  borderRadius: 24,
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  "欢迎来到 CRAZY HUB",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              const Center(
                child: Text(
                  "发现有趣的生活与灵魂",
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                ),
              ),
              const SizedBox(height: 60),

              // 手机号输入框
              _buildTextField(
                controller: _phoneController,
                hint: "请输入手机号",
                icon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
                suffix: _countdown > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          "${_countdown}s",
                          style: const TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : TextButton(
                        onPressed: _isLoading ? null : _handleSendOtp,
                        child: const Text(
                          "获取验证码",
                          style: TextStyle(
                            color: Color(0xFF6C63FF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
              ),

              // 验证码输入框 (条件渲染)
              if (_showOtpField) ...[
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _otpController,
                  hint: "请输入验证码",
                  icon: Icons.verified_user_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                _buildActionButton("登录 / 注册", _handleVerifyOtp),
              ],

              const SizedBox(height: 40),

              // 其他方式分割线
              Row(
                children: [
                  Expanded(
                    child: Divider(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "其他方式",
                      style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 社交/邮箱登录按钮
              Center(
                child: CrazyIconButton(
                  icon: Icons.email_outlined,
                  onTap: _showEmailLoginSheet,
                  bgColor: Colors.white,
                  iconColor: const Color(0xFF6C63FF),
                  size: 24,
                ),
              ),

              const SizedBox(height: 60),
              // 用户协议与隐私政策
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    const Text(
                      "继续操作即视为同意",
                      style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        "《用户协议》",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6C63FF),
                        ),
                      ),
                    ),
                    const Text(
                      "与",
                      style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        "《隐私政策》",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6C63FF),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
