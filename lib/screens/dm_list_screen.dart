import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';
import 'dm_screen.dart';

class DmListScreen extends StatelessWidget {
  // [핵심 수정] 컨트롤러 받기 위한 변수 추가
  final PageController? pageController;

  const DmListScreen({super.key, this.pageController});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FeedProvider>(context);
    final myName = provider.me.name;
    final otherUsers = provider.otherUsers;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // [핵심 수정] 뒤로가기 누르면 Page 0 (홈)으로 이동
            if (pageController != null) {
              pageController!.animateToPage(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut
              );
            }
          },
        ),
        title: Row(
          children: [
            Text(myName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const Icon(Icons.keyboard_arrow_down, size: 20),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.edit_square, size: 24)),
        ],
      ),
      // ... (body 부분은 기존 코드와 동일) ...
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 검색창
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                height: 40,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                child: const TextField(
                  decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      hintText: "Search", border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 8)
                  ),
                ),
              ),
            ),
            // 2. 노트
            SizedBox(
              height: 100,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(left: 16), children: [
                Column(children: [
                  Stack(children: [
                    const CircleAvatar(radius: 35, backgroundImage: NetworkImage("https://via.placeholder.com/150")),
                    Positioned(top: 0, right: 0, child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: const Text("💬", style: TextStyle(fontSize: 12))))
                  ]),
                  const SizedBox(height: 5),
                  const Text("Your note", style: TextStyle(fontSize: 12, color: Colors.grey)),
                ])
              ]),
            ),
            // 3. 헤더
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [Text("Messages", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text("Requests (1)", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))]),
            ),
            // 4. 리스트
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(), shrinkWrap: true, itemCount: otherUsers.length,
              itemBuilder: (context, index) {
                final user = otherUsers[index];
                return ListTile(
                  leading: CircleAvatar(radius: 28, backgroundImage: NetworkImage(user.image)),
                  title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("Sent 3m ago", style: TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.camera_alt_outlined, color: Colors.grey),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DmScreen(targetUser: user))),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}