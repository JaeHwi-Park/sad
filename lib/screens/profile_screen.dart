import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';
import 'upload_flow.dart';
import 'edit_profile_screen.dart'; // 새로 만들 파일 import

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Consumer로 감싸서 내 정보 변경 시 리빌드
    return Consumer<FeedProvider>(
        builder: (context, feed, child) {
          final myPosts = feed.myPosts;
          final itemCount = myPosts.length + 1;

          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Text(feed.me.username, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                  const Icon(Icons.keyboard_arrow_down, color: Colors.black),
                ],
              ),
              backgroundColor: Colors.white,
              elevation: 0,
              actions: const [
                Icon(Icons.add_box_outlined, color: Colors.black), SizedBox(width: 15),
                Icon(Icons.menu, color: Colors.black), SizedBox(width: 15),
              ],
            ),
            body: DefaultTabController(
              length: 2,
              child: NestedScrollView(
                headerSliverBuilder: (context, _) {
                  return [
                    SliverList(
                      delegate: SliverChildListDelegate([
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Stack(
                                    children: [
                                      _buildProfileImage(feed.me.image), // 이미지 로딩 함수 분리
                                      Positioned(
                                        bottom: 0, right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                          child: const CircleAvatar(radius: 10, backgroundColor: Colors.blue, child: Icon(Icons.add, size: 15, color: Colors.white)),
                                        ),
                                      )
                                    ],
                                  ),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _buildStat(myPosts.length, "posts"),
                                        _buildStat(feed.me.followers, "followers"),
                                        _buildStat(feed.me.following, "following"),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(feed.me.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text(feed.me.bio),
                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  Expanded(
                                      child: GestureDetector(
                                          onTap: () {
                                            // [수정] Edit Profile 클릭 시 이동
                                            Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                                          },
                                          child: _buildGrayButton("Edit profile")
                                      )
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(child: _buildGrayButton("Share profile")),
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(5)),
                                    child: const Icon(Icons.person_add_outlined, size: 20, color: Colors.black),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ];
                },
                body: Column(
                  children: [
                    const TabBar(
                      indicatorColor: Colors.black,
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.grey,
                      tabs: [Tab(icon: Icon(Icons.grid_on)), Tab(icon: Icon(Icons.person_pin_outlined))],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          GridView.builder(
                            itemCount: itemCount,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2),
                            itemBuilder: (context, index) {
                              if (index == myPosts.length) {
                                return GestureDetector(
                                  onTap: () => showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (_) => const CreateModal()),
                                  child: Container(color: Colors.grey[200], child: const Center(child: Icon(Icons.add, size: 40, color: Colors.black))),
                                );
                              }
                              final post = myPosts[index];
                              return post.contentImage != null && !post.contentImage!.startsWith('http')
                                  ? Image.file(File(post.contentImage!), fit: BoxFit.cover)
                                  : Image.network(post.contentImage ?? "", fit: BoxFit.cover);
                            },
                          ),
                          const Center(child: Text("Tagged photos")),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
    );
  }

  // 프로필 이미지 로딩 헬퍼 함수 (파일/네트워크 구분)
  Widget _buildProfileImage(String imagePath) {
    if (imagePath.startsWith('http')) {
      return CircleAvatar(radius: 40, backgroundImage: NetworkImage(imagePath));
    } else {
      return CircleAvatar(radius: 40, backgroundImage: FileImage(File(imagePath)));
    }
  }

  Widget _buildStat(int count, String label) {
    return Column(children: [Text("$count", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), Text(label)]);
  }
  Widget _buildGrayButton(String text) {
    return Container(padding: const EdgeInsets.symmetric(vertical: 8), alignment: Alignment.center, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(5)), child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)));
  }
}