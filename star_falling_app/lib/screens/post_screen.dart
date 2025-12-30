import 'package:flutter/material.dart';

class PostScreen extends StatelessWidget {
  const PostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('게시물 목록', style: TextStyle(color: Colors.white, fontSize: 24)),
    );
  }
}