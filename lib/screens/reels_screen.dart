import 'package:flutter/material.dart';
import '../widgets/reel_item.dart';

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // 안드로이드 에뮬/기기 인터넷 권한 필요
    final urls = [
      "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",
      "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4"
    ];
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text("Reels"), backgroundColor: Colors.transparent),
      body: PageView.builder(scrollDirection: Axis.vertical, itemCount: urls.length, itemBuilder: (c, i) => ReelItem(url: urls[i])),
    );
  }
}