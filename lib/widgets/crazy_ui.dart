import 'package:flutter/material.dart';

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
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: content);
    }

    return content;
  }
}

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
    this.borderRadius = 55, // Circular by default
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(borderRadius),
        image: avatarUrl != null && avatarUrl!.startsWith('http')
            ? DecorationImage(
                image: NetworkImage(avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: avatarUrl == null || !avatarUrl!.startsWith('http')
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
