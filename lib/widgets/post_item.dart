import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';
import 'comment_bottom_sheet.dart';

class PostItem extends StatelessWidget {
  final Post post;
  const PostItem({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final feedProvider = Provider.of<FeedProvider>(context, listen: false);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Header
      ListTile(
        leading: CircleAvatar(backgroundImage: NetworkImage(post.userImage)),
        title: Text(post.userName, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.more_vert, color: Colors.black),
      ),

      // Image (Double Tap to Like)
      GestureDetector(
        onDoubleTap: () {
          if (!post.isLiked) {
            feedProvider.togglePostLike(post.id);
          }
        },
        child: SizedBox(
          height: 400,
          width: double.infinity,
          child: post.contentImage != null
              ? (post.contentImage!.startsWith('http')
              ? Image.network(post.contentImage!, fit: BoxFit.cover)
              : Image.file(File(post.contentImage!), fit: BoxFit.cover))
              : const Center(child: Icon(Icons.image_not_supported)),
        ),
      ),

      // Actions
      Row(children: [
        // Like
        IconButton(
          icon: Icon(post.isLiked ? Icons.favorite : Icons.favorite_border, color: post.isLiked ? Colors.red : Colors.black),
          onPressed: () => feedProvider.togglePostLike(post.id),
        ),
        // Comment
        IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.black),
            onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => CommentBottomSheet(postId: post.id)
            )
        ),
        // [추가] Repost Icon
        IconButton(
          icon: const Icon(Icons.repeat, color: Colors.black), // 리포스트 아이콘
          onPressed: () {},
        ),
        // Share
        IconButton(
          icon: const Icon(Icons.send_outlined, color: Colors.black),
          onPressed: () {},
        ),
        const Spacer(),
        // Bookmark
        const Icon(Icons.bookmark_border, color: Colors.black),
        const SizedBox(width: 10),
      ]),

      // Likes & Caption
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("좋아요 ${post.likes}개", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        RichText(text: TextSpan(style: const TextStyle(color: Colors.black), children: [
          TextSpan(text: "${post.userName} ", style: const TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: post.caption)
        ])),
        const SizedBox(height: 5),
        Text("${post.comments.length} comments", style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 5),
        Text("${post.timestamp.minute}분 전", style: const TextStyle(color: Colors.grey, fontSize: 10))
      ])),
      const SizedBox(height: 20),
    ]);
  }
}