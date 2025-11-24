enum VideoSourceType { youtube, server }

class VideoData {
  final String url;
  final VideoSourceType type;
  final String title;

  VideoData({required this.url, required this.type, required this.title});
}

// Helper to determine type (simple implementation)
VideoSourceType determineSourceType(String url) {
  if (url.contains('youtu.be') || url.contains('youtube.com')) {
    return VideoSourceType.youtube;
  }
  return VideoSourceType.server;
}