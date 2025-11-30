import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';
import 'other_profile_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final users = Provider.of<FeedProvider>(context).otherUsers;
    return Scaffold(
      appBar: AppBar(title: Container(padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(10)), child: const TextField(decoration: InputDecoration(border: InputBorder.none, hintText: "Search", icon: Icon(Icons.search))))),
      body: ListView.builder(itemCount: users.length, itemBuilder: (c, i) => ListTile(
        leading: CircleAvatar(backgroundImage: NetworkImage(users[i].image)),
        title: Text(users[i].name, style: const TextStyle(color: Colors.white)),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OtherProfileScreen(userId: users[i].id))),
      )),
    );
  }
}