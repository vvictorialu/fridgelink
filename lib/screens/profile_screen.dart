import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override Widget build(BuildContext c) =>
    Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: Center(child: Text('User preferences here')),
    );
}