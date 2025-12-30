import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:star_falling_app/screens/hobby_screen.dart';
import 'package:star_falling_app/screens/login_screen.dart';
import 'package:star_falling_app/screens/message_screen.dart';
import 'package:star_falling_app/screens/mypage_screen.dart';
import 'package:star_falling_app/screens/post_screen.dart';
import 'package:star_falling_app/widgets/main_navigation_bar.dart';

class HomeScreen extends StatefulWidget {
  final String nickname;

  const HomeScreen({super.key, required this.nickname});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 2; // 홈 화면(인덱스 2)을 기본으로 설정
  late String _nickname; // 닉네임 상태 변수 추가

  @override
  void initState() {
    super.initState();
    _nickname = widget.nickname; // 초기값 설정
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 각 탭에 보여질 화면들 (현재는 텍스트로 구분)
    final List<Widget> widgetOptions = <Widget>[
      const PostScreen(),
      const MessageScreen(),
      Center(
        child: Text(
          '$_nickname님,\n환영합니다!', // 상태 변수 사용
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      const HobbyScreen(),
      MyPageScreen(
        nickname: _nickname,
        onNicknameUpdated: (newName) {
          setState(() => _nickname = newName); // 닉네임 변경 시 상태 업데이트
        },
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Transform(
          transform: Matrix4.diagonal3Values(1.2, 1.0, 1.0), // 가로로 1.2배 늘려서 장평 조절
          alignment: Alignment.centerLeft,
          child: Text(
            ' 별똥별',
            style: GoogleFonts.nanumBrushScript(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              shadows: [const Shadow(blurRadius: 15.0, color: Color.fromARGB(255, 201, 203, 62))],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              // 로그아웃 시 로그인 화면으로 이동
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: MainNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}