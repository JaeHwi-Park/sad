import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final noti = Provider.of<FeedProvider>(context).notifications;
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: ListView.builder(itemCount: noti.length, itemBuilder: (c, i) => ListTile(
        leading: CircleAvatar(backgroundImage: NetworkImage(noti[i].userImage)),
        title: Text("${noti[i].userName} ${noti[i].content}", style: const TextStyle(color: Colors.white)),
      )),
    );
  }
}