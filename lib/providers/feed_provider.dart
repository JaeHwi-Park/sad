import 'dart:io';
import 'package:flutter/material.dart';

class User {
  final String id;
  final String name; // 이름 (예: jaehwi)
  final String username; // 사용자 아이디 (예: jaehwi428)
  final String image;
  final String bio;
  int followers;
  int following;
  bool isFollowedByMe;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.image,
    required this.bio,
    this.followers = 0,
    this.following = 0,
    this.isFollowedByMe = false,
  });
}

class Comment {
  final String id;
  final String userName;
  final String userImage;
  final String text;
  final DateTime timestamp;
  int likes;
  bool isLiked;
  List<Comment> replies;

  Comment({
    required this.id,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.timestamp,
    this.likes = 0,
    this.isLiked = false,
    this.replies = const [],
  });
}

class Post {
  final String id;
  final String userName;
  final String userImage;
  final String? contentImage;
  final String caption;
  final DateTime timestamp;
  int likes;
  bool isLiked;
  List<Comment> comments;

  Post({
    required this.id,
    required this.userName,
    required this.userImage,
    this.contentImage,
    required this.caption,
    required this.timestamp,
    this.likes = 0,
    this.isLiked = false,
    this.comments = const [],
  });
}

class ActivityNotification {
  final String userName;
  final String userImage;
  final String content;
  final String type;
  final DateTime timestamp;
  bool isRead;

  ActivityNotification({
    required this.userName,
    required this.userImage,
    required this.content,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });
}

class FeedProvider with ChangeNotifier {
  User _me = User(
    id: "wognl428",
    name: "jaehwi",
    username: "jaehwi428",
    image: "https://via.placeholder.com/150",
    bio: "I'm gonna be the God of Flutter!",
    followers: 3,
    following: 9,
  );

  final List<User> _otherUsers = [
    User(
      id: "u1",
      name: "Winter",
      username: "imwinter", // 추가됨
      image: "https://via.placeholder.com/150",
      bio: "Aespa",
      followers: 999,
    ),
    User(
      id: "u2",
      name: "Flutter Dev",
      username: "flutter_dev", // 추가됨
      image: "https://via.placeholder.com/150",
      bio: "Coding Life",
      followers: 500,
    ),
  ];

  final List<Post> _posts = [
    Post(
      id: "1",
      userName: "ta_junhyuk",
      userImage: "https://via.placeholder.com/150",
      contentImage: "https://via.placeholder.com/600",
      caption: "기본 게시물입니다.",
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      likes: 2,
    ),
  ];

  List<ActivityNotification> _notifications = [];
  int _unreadDmCount = 0;

  User get me => _me;
  List<User> get otherUsers => _otherUsers;
  List<Post> get posts => _posts;
  List<Post> get myPosts => _posts.where((p) => p.userName == _me.username).toList(); // 이름 대신 username으로 매칭하도록 수정
  List<ActivityNotification> get notifications => _notifications;
  int get unreadDmCount => _unreadDmCount;
  int get unreadActivityCount => _notifications.where((n) => !n.isRead).length;

  // 프로필 정보 업데이트 (이름, Bio)
  void updateProfileInfo(String newName, String newBio) {
    _me = User(
      id: _me.id,
      name: newName,
      username: _me.username,
      image: _me.image,
      bio: newBio,
      followers: _me.followers,
      following: _me.following,
    );
    notifyListeners();
  }

  // 프로필 이미지 업데이트
  void updateProfileImage(String newImagePath) {
    _me = User(
      id: _me.id,
      name: _me.name,
      username: _me.username,
      image: newImagePath,
      bio: _me.bio,
      followers: _me.followers,
      following: _me.following,
    );
    notifyListeners();
  }

  void togglePostLike(String postId) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      _posts[idx].isLiked = !_posts[idx].isLiked;
      _posts[idx].likes += _posts[idx].isLiked ? 1 : -1;
      notifyListeners();
    }
  }

  void addPost(String caption, String imagePath) {
    _posts.insert(0, Post(
      id: DateTime.now().toString(),
      userName: _me.username, // 게시물 작성자도 username 사용
      userImage: _me.image,
      contentImage: imagePath,
      caption: caption,
      timestamp: DateTime.now(),
    ));
    _me.followers++;
    notifyListeners();
  }

  void addComment(String postId, String text) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      _posts[idx].comments.add(Comment(
        id: DateTime.now().toString(),
        userName: _me.username,
        userImage: _me.image,
        text: text,
        timestamp: DateTime.now(),
      ));
      notifyListeners();
    }
  }

  void addReply(String postId, String parentId, String text) {
    final pIdx = _posts.indexWhere((p) => p.id == postId);
    if (pIdx != -1) {
      final cIdx = _posts[pIdx].comments.indexWhere((c) => c.id == parentId);
      if (cIdx != -1) {
        _posts[pIdx].comments[cIdx].replies.add(Comment(
          id: DateTime.now().toString(),
          userName: _me.username,
          userImage: _me.image,
          text: text,
          timestamp: DateTime.now(),
        ));
        notifyListeners();
      }
    }
  }

  void toggleFollow(String userId) {
    final idx = _otherUsers.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      var user = _otherUsers[idx];
      user.isFollowedByMe = !user.isFollowedByMe;
      if (user.isFollowedByMe) {
        user.followers++;
        _me.following++;
      } else {
        user.followers--;
        _me.following--;
      }
      notifyListeners();
    }
  }

  void simulateIncomingNotification() {
    Future.delayed(const Duration(seconds: 4), () {
      _notifications.insert(0, ActivityNotification(
        userName: "imwinter",
        userImage: "https://via.placeholder.com/150",
        content: "님이 댓글을 남겼습니다.",
        type: "comment",
        timestamp: DateTime.now(),
      ));
      notifyListeners();
    });
    Future.delayed(const Duration(seconds: 6), () {
      _unreadDmCount++;
      notifyListeners();
    });
  }

  void markNotificationsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void clearDmCount() {
    _unreadDmCount = 0;
    notifyListeners();
  }
}