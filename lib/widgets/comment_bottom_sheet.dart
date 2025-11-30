import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';

class CommentBottomSheet extends StatefulWidget {
  final String postId;
  const CommentBottomSheet({super.key, required this.postId});
  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> {
  final _ctrl = TextEditingController();
  String? _replyId;

  @override
  Widget build(BuildContext context) {
    final feed = Provider.of<FeedProvider>(context);
    final post = feed.posts.firstWhere((p) => p.id == widget.postId);
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      // [수정됨] 배경 흰색
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(children: [
        const SizedBox(height: 10), Container(width: 40, height: 4, color: Colors.grey[300]), const SizedBox(height: 10),
        Expanded(child: ListView.builder(itemCount: post.comments.length, itemBuilder: (c, i) {
          final com = post.comments[i];
          return Column(children: [
            // [수정됨] 글자색 검은색
            ListTile(leading: CircleAvatar(backgroundImage: NetworkImage(com.userImage)), title: Text(com.text, style: const TextStyle(color: Colors.black)), subtitle: TextButton(onPressed: () => setState(() => _replyId = com.id), child: const Text("Reply", style: TextStyle(fontSize: 10)))),
            ...com.replies.map((r) => Padding(padding: const EdgeInsets.only(left: 40), child: ListTile(leading: CircleAvatar(radius: 10, backgroundImage: NetworkImage(r.userImage)), title: Text(r.text, style: const TextStyle(color: Colors.black)))))
          ]);
        })),
        if (_replyId != null) Container(color: Colors.grey[200], padding: const EdgeInsets.all(8), child: Row(children: [const Text("Replying...", style: TextStyle(color: Colors.black)), const Spacer(), IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => setState(() => _replyId = null))])),
        Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 10, left: 10, right: 10), child: Row(children: [
          // [수정됨] 입력창 글자색 검은색, 배경 회색
          Expanded(child: TextField(controller: _ctrl, style: const TextStyle(color: Colors.black), decoration: InputDecoration(hintText: "댓글 달기...", hintStyle: const TextStyle(color: Colors.grey), filled: true, fillColor: Colors.grey[200], border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5)))),
          IconButton(icon: const Icon(Icons.send, color: Colors.blue), onPressed: () {
            if (_replyId == null) feed.addComment(widget.postId, _ctrl.text); else feed.addReply(widget.postId, _replyId!, _ctrl.text);
            _ctrl.clear(); setState(() => _replyId = null);
          })
        ]))
      ]),
    );
  }
}