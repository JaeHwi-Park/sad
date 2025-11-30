import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';

class OtherProfileScreen extends StatelessWidget {
  final String userId;
  const OtherProfileScreen({super.key, required this.userId});
  @override
  Widget build(BuildContext context) {
    return Consumer<FeedProvider>(builder: (context, feed, _) {
      final user = feed.otherUsers.firstWhere((u) => u.id == userId);
      return Scaffold(
        appBar: AppBar(title: Text(user.name)),
        body: Column(children: [
          Padding(padding: const EdgeInsets.all(16), child: Row(children: [
            CircleAvatar(radius: 40, backgroundImage: NetworkImage(user.image)),
            Expanded(child: Column(children: [
              Text(user.bio),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: user.isFollowedByMe ? Colors.grey : Colors.blue),
                onPressed: () => feed.toggleFollow(user.id),
                child: Text(user.isFollowedByMe ? "Following" : "Follow"),
              )
            ]))
          ])),
          const Divider(color: Colors.grey),
          const Expanded(child: Center(child: Icon(Icons.lock_outline, size: 50)))
        ]),
      );
    });
  }
}