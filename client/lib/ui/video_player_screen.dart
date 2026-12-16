import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({
    super.key,
    required this.title,
    this.networkUrl,
    this.filePath,
  });

  final String title;
  final String? networkUrl;
  final String? filePath;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final VideoPlayerController controller;
      if (widget.filePath != null) {
        controller = VideoPlayerController.file(File(widget.filePath!));
      } else if (widget.networkUrl != null) {
        controller = VideoPlayerController.networkUrl(Uri.parse(widget.networkUrl!));
      } else {
        setState(() => _error = 'Nothing to play');
        return;
      }
      _controller = controller;
      controller.addListener(() {
        if (mounted) setState(() {});
      });
      await controller.initialize();
      await controller.play();
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: Center(
        child: _error != null
            ? Text(_error!, style: const TextStyle(color: Colors.white))
            : controller == null || !controller.value.isInitialized
                ? const CircularProgressIndicator()
                : AspectRatio(
                    aspectRatio: controller.value.aspectRatio == 0
                        ? 16 / 9
                        : controller.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        VideoPlayer(controller),
                        VideoProgressIndicator(controller, allowScrubbing: true),
                        Align(
                          alignment: Alignment.center,
                          child: IconButton(
                            iconSize: 64,
                            color: Colors.white,
                            onPressed: () {
                              setState(() {
                                controller.value.isPlaying
                                    ? controller.pause()
                                    : controller.play();
                              });
                            },
                            icon: Icon(
                              controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
