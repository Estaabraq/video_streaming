import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class MP4PlayerWidget extends StatelessWidget {
  final VideoPlayerController controller;
  const MP4PlayerWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        GestureDetector(
          onTap: () {
            controller.value.isPlaying ? controller.pause() : controller.play();
          },
          child: AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: VideoPlayer(controller),
          ),
        ),
        VideoProgressIndicator(controller, allowScrubbing: true),
        if (!controller.value.isPlaying)
          Center(
            child: Icon(Icons.play_arrow, size: 60, color: Colors.white70),
          ),
      ],
    );
  }
}
