// lib/main.dart
import 'package:flutter/material.dart';
import 'package:star_falling_app/screens/splash_screen.dart'; // 스플래시 화면 불러오기

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: SplashScreen(),
  ));
}