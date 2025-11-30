import 'dart:io'; // File import
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Provider import
import '../providers/feed_provider.dart'; // FeedProvider import
import 'root_app.dart';
import 'search_screen.dart';
import 'upload_flow.dart';
import 'reels_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  final List<Widget> _pages = [
    const RootApp(), const SearchScreen(), const SizedBox(), const ReelsScreen(), const ProfileScreen()
  ];

  @override
  Widget build(BuildContext context) {
    // Consumer로 감싸서 프로필 사진 변경 감지
    return Consumer<FeedProvider>(
        builder: (context, feed, child) {
          return Scaffold(
            body: IndexedStack(index: _idx, children: _pages),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _idx,
              onTap: (i) {
                if (i == 2) { showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (_) => const CreateModal()); return; }
                setState(() => _idx = i);
              },
              type: BottomNavigationBarType.fixed,
              showSelectedLabels: false, showUnselectedLabels: false,
              items: [
                const BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
                const BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
                const BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: 'Upload'),
                const BottomNavigationBarItem(icon: Icon(Icons.movie_creation_outlined), label: 'Reels'),
                // [핵심 수정] 프로필 사진 아이콘 동적 바인딩
                BottomNavigationBarItem(
                    icon: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _idx == 4 ? Colors.black : Colors.transparent, width: 2) // 선택 시 테두리
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: _buildProfileIcon(feed.me.image),
                      ),
                    ),
                    label: 'Profile'
                ),
              ],
            ),
          );
        }
    );
  }

  // 이미지 경로에 따라 네트워크/로컬 파일 구분해서 보여주는 함수
  Widget _buildProfileIcon(String imagePath) {
    if (imagePath.startsWith('http')) {
      return CircleAvatar(backgroundImage: NetworkImage(imagePath));
    } else {
      return CircleAvatar(backgroundImage: FileImage(File(imagePath)));
    }
  }
}