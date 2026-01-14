import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  final Function(int)? onNavigate;
  const ProfilePage({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("个人中心", style: TextStyle(fontSize: 24)));
  }
}
