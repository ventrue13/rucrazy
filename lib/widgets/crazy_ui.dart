import 'package:flutter/material.dart';

/// CrazyButton: 一个简单的圆角点击按钮容器
class CrazyButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color color;
  final double padding;

  const CrazyButton({
    super.key,
    required this.child,
    required this.onTap,
    this.color = Colors.white,
    this.padding = 12,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: child,
      ),
    );
  }
}

/// CrazyIconButton: 基于 CrazyButton 的图标按钮
class CrazyIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color bgColor;
  final Color iconColor;
  final double size;

  const CrazyIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.bgColor = const Color(0xFFF3F4F6),
    this.iconColor = Colors.black,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return CrazyButton(
      onTap: onTap,
      color: bgColor,
      padding: 12,
      child: Icon(icon, size: size, color: iconColor),
    );
  }
}

/// CrazyCard: 通用卡片组件，支持阴影和圆角
class CrazyCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final double borderRadius;
  final Offset shadowOffset;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  const CrazyCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderRadius = 16,
    this.shadowOffset = Offset.zero,
    this.margin,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadowOffset != Offset.zero
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: shadowOffset,
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}

/// CrazyBadge: 状态标签/徽章组件
class CrazyBadge extends StatelessWidget {
  final String label;
  final Color color;
  final double fontSize;

  const CrazyBadge({
    super.key,
    required this.label,
    required this.color,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: fontSize,
          color: color,
        ),
      ),
    );
  }
}

/// CrazyTextField: 统一风格的输入框
class CrazyTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final Widget? prefixIcon;
  final int? maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  const CrazyTextField({
    super.key,
    this.controller,
    this.hintText,
    this.prefixIcon,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: const Color(0xFFF3F4F6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}

/// CrazyAvatar: 头像组件，支持网络图片和首字母回退
class CrazyAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String? fallbackText;
  final double size;
  final double borderRadius;

  const CrazyAvatar({
    super.key,
    this.avatarUrl,
    this.fallbackText,
    this.size = 55,
    this.borderRadius = 55, // 默认圆形
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValidUrl = avatarUrl != null && avatarUrl!.startsWith('http');

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(borderRadius),
        image: hasValidUrl
            ? DecorationImage(
                image: NetworkImage(avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: !hasValidUrl
          ? Center(
              child: Text(
                fallbackText?.isNotEmpty == true
                    ? fallbackText![0].toUpperCase()
                    : "?",
                style: TextStyle(
                  fontSize: size * 0.4,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            )
          : null,
    );
  }
}
