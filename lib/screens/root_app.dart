import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'dm_list_screen.dart'; // [수정] DmScreen 대신 DmListScreen

class RootApp extends StatefulWidget {
  const RootApp({super.key});

  @override
  State<RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<RootApp> {
  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _pageController,
      physics: const BouncingScrollPhysics(),
      children: [
        // 홈 화면에도 컨트롤러 전달 (DM 아이콘 누를 때 이동용)
        HomeScreen(pageController: _pageController),

        // [핵심 수정] DM 목록 화면에도 컨트롤러 전달 (뒤로가기 버튼용)
        DmListScreen(pageController: _pageController)
      ],
    );
  }
}