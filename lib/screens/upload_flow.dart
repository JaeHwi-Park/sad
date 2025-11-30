import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';


class CreateModal extends StatelessWidget {
  const CreateModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // 여기에 있어야 함
        children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const Padding(padding: EdgeInsets.all(15), child: Text("Create", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          const Divider(height: 1),
          _buildItem(context, Icons.movie_outlined, "Reel"),
          const Divider(height: 1, indent: 50),
          _buildItem(context, Icons.grid_on, "Post", onTap: () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GalleryScreen()));
          }),
          const Divider(height: 1, indent: 50),
          _buildItem(context, Icons.grid_view, "Share only to profile", isNew: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext context, IconData icon, String text, {bool isNew = false, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Row(
        children: [
          Text(text),
          if (isNew) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(4)),
              child: const Text("New", style: TextStyle(color: Colors.white, fontSize: 10)),
            )
          ]
        ],
      ),
      onTap: onTap ?? () {},
    );
  }
}


class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final List<String> _dummyImages = [
    "https://via.placeholder.com/400/0000FF/808080?text=Dragon",
    "https://via.placeholder.com/400/FF0000/FFFFFF?text=Red",
    "https://via.placeholder.com/400/00FF00/000000?text=Green",
    "https://via.placeholder.com/400/FFFF00/000000?text=Yellow",
  ];
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: const Row(children: [Text("Recents", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)), Icon(Icons.keyboard_arrow_down, color: Colors.black)]),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => EditScreen(imagePath: _dummyImages[_selectedIndex])));
            },
            child: const Text("Next", style: TextStyle(color: Colors.blue, fontSize: 16, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.grey[100],
                  child: Image.network(
                    _dummyImages[_selectedIndex],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                  ),
                ),
                Positioned(
                  bottom: 10, left: 10,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                    child: const Icon(Icons.open_in_full, color: Colors.white, size: 20),
                  ),
                )
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Recent", style: TextStyle(fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(20)),
                  child: const Row(children: [Icon(Icons.copy, color: Colors.white, size: 16), SizedBox(width: 5), Text("SELECT MULTIPLE", style: TextStyle(color: Colors.white, fontSize: 12))]),
                )
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: GridView.builder(
              itemCount: 20,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 1, mainAxisSpacing: 1),
              itemBuilder: (context, index) {
                final img = _dummyImages[index % _dummyImages.length];
                return GestureDetector(
                  onTap: () => setState(() => _selectedIndex = index % _dummyImages.length),
                  child: Opacity(
                    opacity: (index % _dummyImages.length) == _selectedIndex ? 0.5 : 1.0,
                    child: Image.network(
                      img,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[300], child: const Icon(Icons.image, color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            height: 50, color: Colors.white,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: const [Text("GALLERY", style: TextStyle(fontWeight: FontWeight.bold)), Text("PHOTO", style: TextStyle(color: Colors.grey)), Text("VIDEO", style: TextStyle(color: Colors.grey))]),
          )
        ],
      ),
    );
  }
}


class EditScreen extends StatelessWidget {
  final String imagePath;
  const EditScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: const [
          Icon(Icons.music_note, color: Colors.black), SizedBox(width: 15),
          Icon(Icons.text_fields, color: Colors.black), SizedBox(width: 15),
          Icon(Icons.sticky_note_2, color: Colors.black), SizedBox(width: 15)
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: Image.network(imagePath, fit: BoxFit.contain), // fit: contain으로 비율 유지
                ),
                // 화면 확대 디자인 아이콘
                Positioned(
                  bottom: 15,
                  left: 15,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                    child: const Icon(Icons.open_in_full, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),

          // [수정] 음악 선택 UI (가로 스크롤 앨범)
          Container(
            height: 140, // 높이 확보
            color: Colors.white,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    children: [
                      // 1. Browse 버튼
                      _musicItem(Icons.library_music, "Browse", isIcon: true),
                      // 2. 앨범들 (더미 데이터)
                      _musicItem("https://via.placeholder.com/100/FFC0CB?text=Music", "A day filled..", sub: "푸그"),
                      _musicItem("https://via.placeholder.com/100/ADD8E6?text=Totoro", "이웃집 토토로", sub: "달콤하루"),
                      _musicItem("https://via.placeholder.com/100/FFA500?text=Cocktail", "If it's cute..", sub: "Moon Blues"),
                      _musicItem("https://via.placeholder.com/100/90EE90?text=Nature", "벼랑 위의..", sub: "지브리"),
                    ],
                  ),
                ),
                // 하단 Next 바
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(20)),
                        child: const Text("Edit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          // Next -> Info Sheet
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (_) => InfoSheet(
                              onOk: () {
                                Navigator.pop(context);
                                Navigator.push(context, MaterialPageRoute(builder: (_) => NewPostScreen(imagePath: imagePath)));
                              },
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                        child: const Text("Next ->"),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _musicItem(dynamic imageOrIcon, String title, {String? sub, bool isIcon = false}) {
    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: 10),
      child: Column(
        children: [
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              image: isIcon ? null : DecorationImage(image: NetworkImage(imageOrIcon), fit: BoxFit.cover),
            ),
            child: isIcon ? Icon(imageOrIcon, size: 30) : null,
          ),
          const SizedBox(height: 5),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          if (sub != null) Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}


class InfoSheet extends StatelessWidget {
  final VoidCallback onOk;
  const InfoSheet({super.key, required this.onOk});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.all(20),
      // [수정] mainAxisSize 삭제 (Container에는 없음)
      child: Column(
        mainAxisSize: MainAxisSize.min, // [수정] 여기로 이동
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text("Sharing posts", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 20),
          _infoItem(Icons.public, "Your account is public, so anyone can discover your posts."),
          _infoItem(Icons.cached, "Anyone can reuse all or part of your post in remixes."),
          _infoItem(Icons.settings, "You can turn off reuse in settings."),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onOk,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 15)),
              child: const Text("OK"),
            ),
          ),
          const SizedBox(height: 10),
          const Text("Manage settings", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
  Widget _infoItem(IconData icon, String text) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 24), const SizedBox(width: 15), Expanded(child: Text(text, style: const TextStyle(fontSize: 14))) ]));
}


class NewPostScreen extends StatefulWidget {
  final String imagePath;
  const NewPostScreen({super.key, required this.imagePath});
  @override
  State<NewPostScreen> createState() => _NewPostScreenState();
}

class _NewPostScreenState extends State<NewPostScreen> {
  final _captionCtrl = TextEditingController();

  Widget _buildSafeImage() {
    if (widget.imagePath.startsWith('http')) {
      return Image.network(
        widget.imagePath,
        width: 120, height: 120,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 120, height: 120,
            color: Colors.grey[300],
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.image_not_supported, size: 30, color: Colors.grey),
                SizedBox(height: 5),
                Text("No Internet", style: TextStyle(fontSize: 10, color: Colors.grey))
              ],
            ),
          );
        },
      );
    } else {
      return Image.file(File(widget.imagePath), width: 120, height: 120, fit: BoxFit.contain);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: const Text("New post", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _handleShare,
            child: const Text("Share", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(child: _buildSafeImage()),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _captionCtrl,
                decoration: const InputDecoration(
                  hintText: "Write a caption...",
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                maxLines: 3,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _smallButton(Icons.poll_outlined, "Poll"),
                  const SizedBox(width: 10),
                  _smallButton(Icons.question_answer_outlined, "Prompt"),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            _menuItem(Icons.label_outline, "Tag people"),
            _menuItem(Icons.location_on_outlined, "Add location"),
            _menuItem(Icons.visibility_outlined, "Audience", trailing: "Everyone"),
            _menuItem(Icons.ios_share, "Also share on...", trailing: "Off", isNew: true),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
          ],
        ),
      ),
    );
  }

  Widget _smallButton(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[700]),
          const SizedBox(width: 5),
          Text(text, style: TextStyle(fontSize: 12, color: Colors.grey[800], fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String text, {String? trailing, bool isNew = false}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(text),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null) Text(trailing, style: const TextStyle(color: Colors.grey)),
          if (isNew) ...[
            const SizedBox(width: 5),
            Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2), decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(4)), child: const Text("New", style: TextStyle(color: Colors.white, fontSize: 10)))
          ],
          const Icon(Icons.chevron_right, color: Colors.grey)
        ],
      ),
    );
  }

  void _handleShare() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const FacebookSheet(),
    ).then((result) async {
      if (result == 'not_now') {
        Provider.of<FeedProvider>(context, listen: false).addPost(_captionCtrl.text, widget.imagePath);
        Navigator.of(context).popUntil((route) => route.isFirst);
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (_) => const PauseSheet(),
          );
        }
      }
    });
  }
}


class FacebookSheet extends StatelessWidget {
  const FacebookSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.all(20),
      // [수정] mainAxisSize 삭제
      child: Column(
        mainAxisSize: MainAxisSize.min, // [수정] 여기로 이동
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text("Always share posts to Facebook?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 20),
          _fbItem(Icons.facebook, "Let your friends see your posts, no matter which app they're on.", isBlue: true),
          _fbItem(Icons.lock_outline, "You will share as JAEHWI PARK. Your audience for posts on Facebook is Only me."),
          _fbItem(Icons.settings, "You can change your sharing settings in Accounts Center."),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text("Share posts"))),
          TextButton(onPressed: () => Navigator.pop(context, 'not_now'), child: const Text("Not now", style: TextStyle(color: Colors.black)))
        ],
      ),
    );
  }
  Widget _fbItem(IconData icon, String text, {bool isBlue = false}) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: isBlue ? Colors.blue : Colors.black), const SizedBox(width: 15), Expanded(child: Text(text, style: const TextStyle(fontSize: 14))) ]));
}


class PauseSheet extends StatelessWidget {
  const PauseSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text("Pause these messages?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          const Text("You'll stop seeing messages about sharing to Facebook for 90 days. You can turn on crossposting when you share a story, post or reel.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: Colors.black, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text("Pause"))),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No thanks", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)))
        ],
      ),
    );
  }
}