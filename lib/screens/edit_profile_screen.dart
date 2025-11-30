import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';

// ---------------------------------------------------------
// 1. 메인 편집 화면
// ---------------------------------------------------------
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  bool _avatarPopupShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_avatarPopupShown) {
        showDialog(context: context, builder: (_) => const AvatarPopup()).then((_) {
          setState(() => _avatarPopupShown = true);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final feed = Provider.of<FeedProvider>(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: const Text("Edit profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0,
        actions: const [Icon(Icons.check, color: Colors.blue), SizedBox(width: 15)],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                        onTap: _showPhotoOptionSheet,
                        child: _buildProfileImage(feed.me.image)
                    ),
                    const SizedBox(width: 15),
                    const CircleAvatar(radius: 40, backgroundColor: Colors.grey, child: Icon(Icons.person, size: 40, color: Colors.white)),
                  ],
                ),
                TextButton(onPressed: _showPhotoOptionSheet, child: const Text("Change profile picture", style: TextStyle(color: Colors.blue)))
              ],
            ),
          ),
          _buildField("Name", feed.me.name, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditFieldScreen(title: "Name", initialValue: feed.me.name)))),
          _buildField("Username", feed.me.username),
          _buildField("Pronouns", ""),
          _buildField("Bio", feed.me.bio, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditFieldScreen(title: "Bio", initialValue: feed.me.bio, isBio: true)))),
          const Divider(),
          const ListTile(title: Text("Add link", style: TextStyle(color: Colors.blue))),
          const ListTile(title: Text("Add banners", style: TextStyle(color: Colors.blue))),
          const Divider(),
          const ListTile(title: Text("Personal information settings", style: TextStyle(color: Colors.blue))),
        ],
      ),
    );
  }

  Widget _buildField(String label, String value, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(fontSize: 16)),
            const Divider(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage(String imagePath) {
    if (imagePath.startsWith('http')) {
      return CircleAvatar(radius: 40, backgroundImage: NetworkImage(imagePath));
    } else {
      return CircleAvatar(radius: 40, backgroundImage: FileImage(File(imagePath)));
    }
  }

  void _showPhotoOptionSheet() {
    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => PhotoOptionSheet(onPhotoSelected: _handlePhotoSelection)
    );
  }

  void _handlePhotoSelection(String path) async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const LoadingDialog(text: "Processing..."));
    await Future.delayed(const Duration(seconds: 2));
    Navigator.pop(context); // 로딩 닫기
    Provider.of<FeedProvider>(context, listen: false).updateProfileImage(path);
    Navigator.pop(context); // 시트 닫기
  }
}

// ---------------------------------------------------------
// 2. 아바타 팝업
// ---------------------------------------------------------
class AvatarPopup extends StatelessWidget {
  const AvatarPopup({super.key});
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Column(children: const [Icon(Icons.groups, size: 50), SizedBox(height: 10), Text("Create your avatar", style: TextStyle(fontWeight: FontWeight.bold))]),
      content: const Text("Get your own personalized stickers to share in stories and chats.", textAlign: TextAlign.center),
      actions: [
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: (){}, child: const Text("Create avatar"))),
        Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text("Not now")))
      ],
    );
  }
}

// ---------------------------------------------------------
// 3. 사진 선택 시트
// ---------------------------------------------------------
class PhotoOptionSheet extends StatelessWidget {
  final Function(String) onPhotoSelected;
  const PhotoOptionSheet({super.key, required this.onPhotoSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10), Container(width: 40, height: 4, color: Colors.grey[300]),
          ListTile(leading: const Icon(Icons.photo_library), title: const Text("Choose from library"), onTap: () async {
            Navigator.pop(context);
            final xFile = await ImagePicker().pickImage(source: ImageSource.gallery);
            if (xFile != null) onPhotoSelected(xFile.path);
          }),
          ListTile(leading: const Icon(Icons.facebook), title: const Text("Import from Facebook")),
          ListTile(leading: const Icon(Icons.camera_alt), title: const Text("Take photo")),
          const ListTile(leading: Icon(Icons.delete, color: Colors.red), title: Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// 4. 이름/Bio 변경 화면 (실시간 카운팅 기능 추가됨)
// ---------------------------------------------------------
class EditFieldScreen extends StatefulWidget {
  final String title;
  final String initialValue;
  final bool isBio;
  const EditFieldScreen({super.key, required this.title, required this.initialValue, this.isBio = false});
  @override
  State<EditFieldScreen> createState() => _EditFieldScreenState();
}

class _EditFieldScreenState extends State<EditFieldScreen> {
  late TextEditingController _ctrl;
  int _limit = 150; // Bio 글자수 제한 (기본값)

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);

    // [핵심 수정] 텍스트 변경 시마다 화면 갱신 (글자수 실시간 반영)
    _ctrl.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 남은 글자 수 계산
    int remaining = _limit - _ctrl.text.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // X 아이콘 (닫기)
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: Text(widget.title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        // 체크 아이콘 (저장)
        actions: [IconButton(icon: const Icon(Icons.check, color: Colors.blue), onPressed: _handleSave)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: const TextStyle(color: Colors.grey)),

            // 입력창
            TextField(
                controller: _ctrl,
                decoration: const InputDecoration(
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blue)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blue, width: 2)),
                ),
                autofocus: true,
                maxLines: widget.isBio ? 4 : 1 // Bio는 여러 줄
            ),

            if (!widget.isBio) ...[
              const SizedBox(height: 10),
              const Text("Help people discover your account...", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],

            // [핵심 수정] 실시간 글자수 카운터 표시 (Bio일 때만)
            if (widget.isBio) ...[
              const SizedBox(height: 5),
              Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                      "$remaining", // 남은 글자 수 표시 (예: 115)
                      style: TextStyle(
                          color: remaining < 0 ? Colors.red : Colors.grey, // 초과하면 빨간색
                          fontSize: 12
                      )
                  )
              ),
              const SizedBox(height: 10),
              // 하단 안내 문구
              const Divider(),
              const Text(
                "Your bio is visible to everyone on and off Instagram. Learn more",
                style: TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center,
              )
            ]
          ],
        ),
      ),
    );
  }

  void _handleSave() {
    if (!widget.isBio) {
      showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text("Change name to ${_ctrl.text}?"),
            content: const Text("You can only change your name twice within 14 days."),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(onPressed: () {
                Navigator.pop(context);
                _updateAndBack();
              }, child: const Text("Change name"))
            ],
          )
      );
    } else {
      _updateAndBack();
    }
  }

  void _updateAndBack() {
    final feed = Provider.of<FeedProvider>(context, listen: false);
    if (widget.isBio) {
      feed.updateProfileInfo(feed.me.name, _ctrl.text);
    } else {
      feed.updateProfileInfo(_ctrl.text, feed.me.bio);
    }
    Navigator.pop(context);
  }
}

// ---------------------------------------------------------
// 5. 로딩 다이얼로그
// ---------------------------------------------------------
class LoadingDialog extends StatelessWidget {
  final String text;
  const LoadingDialog({super.key, this.text = "Loading..."});
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Row(children: [const CircularProgressIndicator(), const SizedBox(width: 20), Text(text)]),
    );
  }
}