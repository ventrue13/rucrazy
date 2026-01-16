import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Colors extracted from the second image's palette
    const Color bgColor = Color(0xFFFCFDED); // 252, 253, 237
    const Color primaryPurple = Color(0xFF6C63FF);
    const Color darkText = Color(0xFF2D3436);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: bgColor),
        child: SafeArea(
          child: Column(
            children: [
              // Top Navigation Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Logo Section (Inspired by Layout 1)
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    "HAPPY\nMENTAL\nHEALTH",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primaryPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 60),

              // Phone Number Display
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "+86 156 **** 9577",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "更换",
                    style: TextStyle(
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Login Buttons Stack
              _buildLoginButton(
                icon: Icons.phone_android,
                text: "手机号一键登录",
                color: Colors.white,
                textColor: darkText,
              ),
              _buildLoginButton(
                icon: Icons.chat_bubble,
                text: "微信登录",
                color: Colors.white.withValues(alpha: 0.8),
                textColor: darkText,
              ),
              _buildLoginButton(
                icon: Icons.apple,
                text: "Apple ID 登录",
                color: Colors.black,
                textColor: Colors.white,
              ),

              const Spacer(),

              // Agreement Checkbox Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "我已阅读并同意《用户协议》《隐私政策》以及《运营商服务条款》",
                        style: TextStyle(fontSize: 11, color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton({
    required IconData icon,
    required String text,
    required Color color,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
