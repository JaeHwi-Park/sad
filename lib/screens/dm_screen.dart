import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/feed_provider.dart';

class DmScreen extends StatefulWidget {
  final User? targetUser;

  const DmScreen({super.key, this.targetUser});

  @override
  State<DmScreen> createState() => _DmScreenState();
}

class _DmScreenState extends State<DmScreen> {
  final List<Map<String, dynamic>> _msgs = [];
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  File? _img;

  // [수정] 보내기 버튼 활성화 여부 체크 변수
  bool _showSendButton = false;
  bool _typing = false;

  late String chatName;
  late String chatImage;

  @override
  void initState() {
    super.initState();
    chatName = widget.targetUser?.name ?? "AI Assistant";
    chatImage = widget.targetUser?.image ?? "https://via.placeholder.com/150";

    // [핵심 수정] 텍스트 입력 감지 리스너 추가
    _ctrl.addListener(() {
      setState(() {
        // 글자가 있거나 이미지가 있으면 보내기 버튼 활성화
        _showSendButton = _ctrl.text.isNotEmpty || _img != null;
      });
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    if (!_showSendButton) return; // 내용 없으면 전송 불가

    String txt = _ctrl.text;
    File? img = _img;

    setState(() {
      _msgs.insert(0, {"t": txt, "i": img, "me": true, "tm": DateTime.now(), "read": false});
      _ctrl.clear();
      _img = null;
      _showSendButton = false; // 전송 후 버튼 다시 숨기기
      _typing = true;
    });

    // AI 답변 시뮬레이션
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _msgs.insert(0, {"t": "AI Reply to '$txt'", "me": false, "tm": DateTime.now(), "read": true});
        _typing = false;
        if (_msgs.length > 1) _msgs[1]['read'] = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(backgroundImage: NetworkImage(chatImage), radius: 16),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(chatName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Text("Active now", style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
        actions: const [
          Icon(Icons.call_outlined), SizedBox(width: 15),
          Icon(Icons.videocam_outlined), SizedBox(width: 15),
        ],
      ),
      body: Column(
        children: [
          // 1. 메시지 리스트 영역
          Expanded(
              child: ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: _msgs.length,
                  itemBuilder: (c, i) {
                    final m = _msgs[i];
                    final isMe = m['me'];
                    return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                          decoration: BoxDecoration(
                              color: isMe ? const Color(0xFF6A0DAD) : Colors.grey[200], // 보라색 / 회색
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(20),
                                topRight: const Radius.circular(20),
                                bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(2),
                                bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(20),
                              )
                          ),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (m['i'] != null) ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(m['i'], width: 150)),
                                if (m['t'].isNotEmpty) Text(m['t'], style: TextStyle(color: isMe ? Colors.white : Colors.black, fontSize: 15)),
                              ]
                          ),
                        )
                    );
                  }
              )
          ),

          // 2. 입력 상태 표시 (Typing...)
          if (_typing)
            const Padding(
                padding: EdgeInsets.only(left: 16, bottom: 5),
                child: Align(alignment: Alignment.centerLeft, child: Text("Typing...", style: TextStyle(color: Colors.grey, fontSize: 12)))
            ),

          // 3. 하단 입력창 (디자인 수정됨)
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  // 3-1. 왼쪽 카메라 버튼 (파란색 원)
                  Container(
                    margin: const EdgeInsets.only(right: 10),
                    decoration: const BoxDecoration(
                      color: Colors.blue, // 파란색 배경
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      onPressed: () async {
                        final x = await ImagePicker().pickImage(source: ImageSource.gallery);
                        if (x != null) setState(() => _img = File(x.path));
                      },
                    ),
                  ),

                  // 3-2. 텍스트 입력 필드
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: Colors.grey[200], // 연한 회색 배경
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              decoration: const InputDecoration(
                                hintText: "Message...",
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 10),
                              ),
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          // 이미지가 선택되었으면 텍스트필드 안에 미리보기 표시
                          if (_img != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Image.file(_img!, width: 30, height: 30, fit: BoxFit.cover),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // 3-3. 오른쪽 아이콘 영역 (상태에 따라 변경됨)
                  // _showSendButton이 True(글자 있음) -> 보내기 버튼
                  // _showSendButton이 False(글자 없음) -> 마이크, 갤러리, 스티커 아이콘
                  _showSendButton
                      ? GestureDetector(
                    onTap: _send,
                    child: const Text(
                        "Send",
                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)
                    ),
                  )
                      : Row(
                    children: [
                      Icon(Icons.mic_none, color: Colors.grey[700], size: 28),
                      const SizedBox(width: 12),
                      Icon(Icons.image_outlined, color: Colors.grey[700], size: 28),
                      const SizedBox(width: 12),
                      Icon(Icons.sticky_note_2_outlined, color: Colors.grey[700], size: 28),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}