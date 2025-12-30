import 'package:flutter/material.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('메시지 함', style: TextStyle(color: Colors.white, fontSize: 24)),
    );
  }
}