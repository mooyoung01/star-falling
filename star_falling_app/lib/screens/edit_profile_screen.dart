import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart'; // dio 패키지 임포트
import 'package:image_picker/image_picker.dart'; // 이미지 피커 추가

class EditProfileScreen extends StatefulWidget {
  final String currentNickname;
  final String currentBio;
  final List<String> currentKeywords;
  final String? currentImagePath;

  const EditProfileScreen({
    super.key,
    required this.currentNickname,
    this.currentBio = '',
    this.currentKeywords = const [],
    this.currentImagePath,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nicknameController;
  late TextEditingController _bioController;
  late List<String> _keywords;
  
  File? _imageFile; // 선택된 이미지 파일을 저장할 변수
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(text: widget.currentNickname);
    _bioController = TextEditingController(text: widget.currentBio);
    _keywords = List.from(widget.currentKeywords);
    if (widget.currentImagePath != null) {
      _imageFile = File(widget.currentImagePath!);
    }
  }

  // 갤러리에서 사진 가져오기
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024, // 이미지 너비를 1024px로 제한
      maxHeight: 1024, // 이미지 높이를 1024px로 제한
      imageQuality: 80, // 이미지 품질을 80%로 압축
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // 서버로 프로필 전송 (Spring Boot API 호출)
  Future<void> _saveProfile() async {
    final dio = Dio();
    const String apiUrl = "http://172.16.98.224:8081/api/members/profile";

    try {
      // 1. JSON 데이터 생성
      final Map<String, dynamic> profileData = {
        "nickname": _nicknameController.text,
        "introduction": _bioController.text,
        "keywords": _keywords,
      };

      // 2. FormData 생성 (Spring Boot의 @RequestPart와 매칭)
      final formData = FormData();

      // JSON 데이터를 'data' 파트로 추가 (Blob 형태 전송을 위해 application/json 설정)
      formData.files.add(MapEntry(
        'data',
        MultipartFile.fromString(
          jsonEncode(profileData),
          contentType: DioMediaType.parse('application/json'),
        ),
      ));

      // 이미지 파일이 선택되었다면 'image' 파트로 추가
      if (_imageFile != null) {
        formData.files.add(MapEntry(
          'image',
          await MultipartFile.fromFile(
            _imageFile!.path,
            filename: 'profile_image.jpg',
          ),
        ));
      }

      
      final response = await dio.post(apiUrl, data: formData);

      if (response.statusCode == 200) {
        if (!mounted) return;
        Navigator.pop(context, {
          'nickname': _nicknameController.text,
          'bio': _bioController.text,
          'keywords': _keywords,
          'imagePath': _imageFile?.path,
        }); // 변경된 프로필 정보 전달
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('프로필이 성공적으로 저장되었습니다.')),
        );
      }
    } catch (e) {
      print("Error updating profile: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('저장 실패: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('프로필 편집', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.blueAccent),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 프로필 사진 섹션
            Center(
              child: GestureDetector(
                onTap: _pickImage, // 클릭 시 이미지 선택
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey,
                      backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                      child: _imageFile == null
                          ? const Icon(Icons.person, size: 60, color: Colors.white)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.blueAccent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _pickImage,
              child: const Text('사진 변경', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),

            _buildTextField('닉네임', _nicknameController),
            const SizedBox(height: 20),
            _buildTextField('자기소개', _bioController, maxLines: 3),
            const SizedBox(height: 20),

            // 키워드 섹션
            Align(
              alignment: Alignment.centerLeft,
              child: Text('내면 키워드', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._keywords.map((keyword) => Chip(
                      label: Text(keyword, style: const TextStyle(color: Colors.blueAccent)),
                      backgroundColor: Colors.white.withOpacity(0.1),
                      deleteIcon: const Icon(Icons.close, size: 18, color: Colors.blueAccent),
                      onDeleted: () {
                        setState(() {
                          _keywords.remove(keyword);
                        });
                      },
                    )),
                ActionChip(
                  label: const Icon(Icons.add, color: Colors.blueAccent, size: 18),
                  backgroundColor: Colors.white.withOpacity(0.05),
                  onPressed: _showAddKeywordDialog, // 키워드 추가 다이얼로그 호출
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 키워드 추가 다이얼로그
  void _showAddKeywordDialog() {
    String newKeyword = "";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("새 키워드 추가"),
        content: TextField(
          onChanged: (value) => newKeyword = value,
          decoration: const InputDecoration(hintText: "키워드를 입력하세요"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("취소")),
          TextButton(
            onPressed: () {
              if (newKeyword.isNotEmpty) {
                setState(() => _keywords.add(newKeyword));
                Navigator.pop(context);
              }
            },
            child: const Text("추가"),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}