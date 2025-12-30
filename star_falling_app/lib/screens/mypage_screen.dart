import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:star_falling_app/screens/edit_profile_screen.dart';

class MyPageScreen extends StatefulWidget {
  final String nickname;
  final Function(String) onNicknameUpdated; // 닉네임 업데이트 콜백 추가

  const MyPageScreen({super.key, required this.nickname, required this.onNicknameUpdated});

  @override
  State<MyPageScreen> createState() => _MyPageScreenState();
}

class _MyPageScreenState extends State<MyPageScreen> {
  String _bio = '';
  List<String> _keywords = ['감성적인', '새벽반', '음악감상'];
  String? _profileImagePath;
  String? _serverProfileImageUrl; // 서버에서 불러온 이미지 URL 저장

  @override
  void initState() {
    super.initState();
    _fetchProfile(); // 화면 초기화 시 프로필 정보 불러오기
  }

  // 서버에서 프로필 정보 가져오기
  Future<void> _fetchProfile() async {
    try {
      final dio = Dio();
      // 닉네임을 기반으로 회원 정보 조회 (API 엔드포인트는 서버 명세에 따라 조정 필요)
      final response = await dio.get('http://172.16.98.224:8081/api/members/${widget.nickname}');

      if (response.statusCode == 200 && response.data != null) {
        if (!mounted) return;
        final data = response.data;
        setState(() {
          _bio = data['introduction'] ?? ''; // ProfileUpdateDto의 introduction 필드 매핑
          if (data['keywords'] != null) {
            _keywords = List<String>.from(data['keywords']);
          }
          _serverProfileImageUrl = data['profileImageUrl']; // 서버에서 주는 이미지 URL 필드명 (가정)
        });
      }
    } catch (e) {
      print('프로필 불러오기 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // 프로필 이미지 결정: 로컬에서 수정한 파일이 있으면 우선 표시, 없으면 서버 URL 사용
    ImageProvider? backgroundImage;
    if (_profileImagePath != null) {
      backgroundImage = FileImage(File(_profileImagePath!));
    } else if (_serverProfileImageUrl != null) {
      // URL이 http로 시작하지 않으면 기본 도메인 추가 (필요 시)
      String imageUrl = _serverProfileImageUrl!;
      if (!imageUrl.startsWith('http')) {
        imageUrl = 'http://172.16.98.224:8081$imageUrl';
      }
      backgroundImage = NetworkImage(imageUrl);
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0D1B),
        body: SafeArea(
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 상단: 닉네임, 내면 키워드, 프로필 사진
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.nickname,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (_bio.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      _bio,
                                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  // 내면 키워드 (예시)
                                  Wrap(
                                    spacing: 4,
                                    children: _keywords.map((k) => _buildKeywordChip(k)).toList(),
                                  ),
                                ],
                              ),
                            ),
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.grey,
                              backgroundImage: backgroundImage,
                              child: backgroundImage == null
                                  ? const Icon(Icons.person, size: 40, color: Colors.white)
                                  : null,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 팔로우 / 팔로워
                        const Row(
                          children: [
                            Text('팔로워 120', style: TextStyle(color: Colors.white70)),
                            SizedBox(width: 16),
                            Text('팔로잉 45', style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 포인트 및 펫 전시관 (카드 형태)
                        Row(
                          children: [
                            Expanded(child: _buildInfoCard(Icons.star, '포인트', '1,250 P')),
                            const SizedBox(width: 10),
                            Expanded(child: _buildInfoCard(Icons.pets, '펫 전시관', '3마리')),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 프로필 편집 / 공유 버튼
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  // 프로필 편집 화면으로 이동하고 결과값(새 닉네임)을 기다림
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditProfileScreen(
                                        currentNickname: widget.nickname,
                                        currentBio: _bio,
                                        currentKeywords: _keywords,
                                        currentImagePath: _profileImagePath,
                                      ),
                                    ),
                                  );
                                  
                                  // 받아온 닉네임이 있다면 상위 위젯(HomeScreen)에 알림
                                  if (result != null && result is Map<String, dynamic>) {
                                    setState(() {
                                      _bio = result['bio'];
                                      _keywords = List<String>.from(result['keywords']);
                                      if (result['imagePath'] != null) {
                                        _profileImagePath = result['imagePath'];
                                      }
                                    });
                                    widget.onNicknameUpdated(result['nickname']);
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.white24),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('프로필 편집', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.white24),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('프로필 공유', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  delegate: _SliverAppBarDelegate(
                    const TabBar(
                      indicatorColor: Colors.white,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey,
                      tabs: [
                        Tab(text: '게시물'),
                        Tab(text: '즐겨찾기'),
                        Tab(text: '취미'),
                      ],
                    ),
                  ),
                  pinned: true,
                ),
              ];
            },
            body: TabBarView(
              children: [
                _buildGridContent('작성한 게시물이 없습니다.'),
                _buildGridContent('즐겨찾기한 항목이 없습니다.'),
                _buildGridContent('취미 공간이 비어있습니다.'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeywordChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '#$label',
        style: const TextStyle(color: Colors.blueAccent, fontSize: 12),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridContent(String emptyMessage) {
    return Center(
      child: Text(
        emptyMessage,
        style: const TextStyle(color: Colors.white54),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: const Color(0xFF0B0D1B),
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}