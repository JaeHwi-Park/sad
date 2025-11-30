import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';
import '../widgets/post_item.dart';
import 'activity_screen.dart';
import 'reels_screen.dart';

class HomeScreen extends StatefulWidget {
  final PageController? pageController;
  const HomeScreen({super.key, this.pageController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FeedProvider>(context, listen: false).simulateIncomingNotification();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FeedProvider>(
      builder: (context, feed, child) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white, // 상단바 흰색
            title: const Text("Instagram", style: TextStyle(fontFamily: 'cursive', fontSize: 32, color: Colors.black)),
            actions: [
              Stack(children: [
                IconButton(icon: const Icon(Icons.favorite_border, color: Colors.black), onPressed: () {
                  feed.markNotificationsRead();
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityScreen()));
                }),
                if (feed.unreadActivityCount > 0)
                  const Positioned(right: 10, top: 10, child: CircleAvatar(radius: 4, backgroundColor: Colors.red))
              ]),
              Stack(children: [
                IconButton(icon: const Icon(Icons.send_outlined, color: Colors.black), onPressed: () {
                  feed.clearDmCount();
                  if (widget.pageController != null) {
                    widget.pageController!.animateToPage(1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  }
                }),
                if (feed.unreadDmCount > 0)
                  Positioned(right: 8, top: 8, child: Container(padding: const EdgeInsets.all(3), decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle), child: Text("${feed.unreadDmCount}", style: const TextStyle(fontSize: 10))))
              ]),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Stories
                SizedBox(height: 100, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: 8, itemBuilder: (c, i) =>
                    Container(margin: const EdgeInsets.all(8), child: const CircleAvatar(radius: 35, backgroundImage: NetworkImage("https://via.placeholder.com/150"))))),
                const Divider(color: Colors.grey),

                // Suggested Reels (배경을 밝은 회색으로)
                Container(
                  height: 250, color: Colors.grey[100], // 흰색 배경과 구분을 위해 아주 밝은 회색
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(padding: EdgeInsets.all(8.0), child: Text("Suggested Reels", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black))),
                      Expanded(child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: 5, itemBuilder: (c, i) =>
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReelsScreen())),
                            // 릴스 썸네일 배경색 조정
                            child: Container(width: 140, margin: const EdgeInsets.symmetric(horizontal: 5), decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)), child: const Center(child: Icon(Icons.play_circle, color: Colors.black))),
                          )
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Posts List
                ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: feed.posts.length,
                    itemBuilder: (c, i) => PostItem(post: feed.posts[i])
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}