import 'dart:io';

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

class ImageViewerScreen extends StatelessWidget {
  const ImageViewerScreen({
    super.key,
    required this.title,
    this.networkUrl,
    this.filePath,
  });

  final String title;
  final String? networkUrl;
  final String? filePath;

  ImageProvider? get _provider {
    if (filePath != null) return FileImage(File(filePath!));
    if (networkUrl != null) return NetworkImage(networkUrl!);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: provider == null
          ? const Center(child: Text('Nothing to view', style: TextStyle(color: Colors.white)))
          : PhotoView(imageProvider: provider),
    );
  }
}
