import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ReelItem extends StatefulWidget {
  final String url;
  const ReelItem({super.key, required this.url});
  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  late VideoPlayerController _con;
  @override
  void initState() {
    super.initState();
    _con = VideoPlayerController.networkUrl(Uri.parse(widget.url))..initialize().then((_) { setState(() {}); _con.play(); _con.setLooping(true); });
  }
  @override
  void dispose() { _con.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      _con.value.isInitialized ? SizedBox.expand(child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: _con.value.size.width, height: _con.value.size.height, child: VideoPlayer(_con)))) : const Center(child: CircularProgressIndicator()),
      const Positioned(bottom: 20, left: 10, child: Text("Reels Video", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      Positioned(right: 10, bottom: 50, child: Column(children: const [Icon(Icons.favorite, color: Colors.white), SizedBox(height: 20), Icon(Icons.comment, color: Colors.white)])),
    ]);
  }
}