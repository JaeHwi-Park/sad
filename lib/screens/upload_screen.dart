import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  File? _file;
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New Post"), actions: [
        if (_file != null) TextButton(onPressed: () {
          Provider.of<FeedProvider>(context, listen: false).addPost(_ctrl.text, _file!.path);
          Navigator.pop(context);
        }, child: const Text("Share", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)))
      ]),
      body: _file == null
          ? Center(child: IconButton(icon: const Icon(Icons.add_a_photo, size: 50), onPressed: () async {
        final x = await ImagePicker().pickImage(source: ImageSource.gallery);
        if (x != null) setState(() => _file = File(x.path));
      }))
          : Column(children: [
        SizedBox(height: 300, width: double.infinity, child: Image.file(_file!, fit: BoxFit.cover)),
        TextField(controller: _ctrl, decoration: const InputDecoration(hintText: "Caption...", contentPadding: EdgeInsets.all(10)), style: const TextStyle(color: Colors.white))
      ]),
    );
  }
}