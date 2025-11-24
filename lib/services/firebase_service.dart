import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../screens/video_screen.dart';
import '../main.dart';

class FirebaseService {
  static Future<void> initializeFirebase() async {
    await Firebase.initializeApp();


    FirebaseMessaging.onBackgroundMessage(_backgroundHandler);


    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("🌟 Foreground message: ${message.data}");
      if (navigatorKey.currentContext != null) {
        final url = message.data["videoUrl"];
        final type = message.data["type"];
        if (url != null && type != null) {
          ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
            SnackBar(
              content: Text("New Video Notification!"),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📌 Notification clicked: ${message.data}");
      _navigateToVideo(message);
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _navigateToVideo(initialMessage);
    }
  }


  static Future<void> _backgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp();
    print("🔥 Background message received: ${message.data}");

  }

  // Navigate to VideoScreen
  static void _navigateToVideo(RemoteMessage message) {
    final url = message.data["videoUrl"];
    final type = message.data["type"];

    if (url != null && type != null && navigatorKey.currentState != null) {
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (_) => VideoScreen(
            videoUrl: url,
            isYouTube: type == "youtube",
          ),
        ),
      );
    }
  }
}
