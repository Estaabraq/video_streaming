import 'package:flutter/material.dart';
import 'package:video_streaming/screens/video_screen.dart';

class HomeScreen extends StatelessWidget {
  final testYouTube = "https://www.youtube.com/watch?v=dQw4w9WgXcQ";
  final testMP4 = "https://samplelib.com/lib/preview/mp4/sample-5s.mp4";

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Video Demo")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: Text("YouTube"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideoScreen(videoUrl: testYouTube, isYouTube: true),
                  ),
                );
              },
            ),
            ElevatedButton(
              child: Text("MP4"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VideoScreen(videoUrl: testMP4, isYouTube: false),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
