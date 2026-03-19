import 'package:flutter/material.dart';
import '../../widgets/crazy_ui.dart';
import '../../services/auth.dart';
import 'change_phone.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // 退出登录
  Future<void> _handleLogout() async {
    try {
      await AuthService.signOut();
      // main.dart 的 StreamBuilder 会自动感知并处理跳转
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("退出失败: $e")));
      }
    }
  }

  Future<void> _handleDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("确认注销？"),
        content: const Text("此操作不可逆，所有数据将被永久删除。"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("取消"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("确认注销", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final success = await AuthService.deleteAccount();
        if (success) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("账号已注销")));
            Navigator.pop(context);
          }
        } else {
          throw Exception("删除失败");
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("注销失败: $e")));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text("设置", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSectionLabel("账号安全"),
            _buildSettingsTile(
              Icons.phone_android_rounded,
              "修改手机号",
              "更新绑定的手机号码",
              const Color(0xFFFEF3C7),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChangePhonePage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildSettingsTile(
              Icons.lock_outline_rounded,
              "修改密码",
              "定期更换密码以保护安全",
              const Color(0xFFF3E8FF),
              onTap: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("修改密码功能暂未开放")));
              },
            ),
            const SizedBox(height: 24),
            _buildSectionLabel("常规设置"),
            _buildSettingsTile(
              Icons.notifications_none_rounded,
              "通知设置",
              "管理推送消息与提醒",
              const Color(0xFFE0F2FE),
              onTap: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("偏好设置暂未开放")));
              },
            ),
            const SizedBox(height: 12),
            _buildSettingsTile(
              Icons.privacy_tip_outlined,
              "隐私设置",
              "谁可以看我的动态与资料",
              const Color(0xFFD1FAE5),
              onTap: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("偏好设置暂未开放")));
              },
            ),
            const SizedBox(height: 24),
            _buildSectionLabel("操作"),
            _buildSettingsTile(
              Icons.logout_rounded,
              "退出登录",
              "安全退出当前账号",
              const Color(0xFFFEE2E2),
              onTap: _handleLogout,
            ),
            const SizedBox(height: 12),
            _buildSettingsTile(
              Icons.no_accounts_outlined,
              "注销账号",
              "永久删除账号及所有数据",
              const Color(0xFFFEE2E2),
              onTap: _handleDeleteAccount,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF9CA3AF),
            fontWeight: FontWeight.w600,
            fontSize: 13,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    IconData icon,
    String title,
    String subtitle,
    Color iconBg, {
    required VoidCallback onTap,
  }) {
    return CrazyCard(
      onTap: onTap,
      borderRadius: 16,
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: Colors.black87),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF111827),
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: Color(0xFFD1D5DB),
          ),
        ],
      ),
    );
  }
}
