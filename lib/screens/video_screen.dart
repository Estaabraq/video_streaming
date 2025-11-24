import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:video_streaming/widgets/mp4_player_widget.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../services/socket_service.dart';
import 'package:flutter/services.dart';

class VideoScreen extends StatefulWidget {
  final String videoUrl;
  final bool isYouTube;

  const VideoScreen({super.key, required this.videoUrl, required this.isYouTube});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  VideoPlayerController? mp4Controller;
  YoutubePlayerController? youtubeController;
  bool loading = true;
  bool isBuffering = false;

  final SocketService socketService = SocketService();
  int likeCount = 0;
  int viewersCount = 0;
  String socketStatus = "Disconnected";
  String viewerMsg = "";

  @override
  void initState() {
    super.initState();
    socketService.initSocket("https://video-socket-server.estabraq.repl.co");

    socketService.likeStream.listen((val) => setState(() => likeCount = val));
    socketService.statusStream.listen((val) => setState(() => socketStatus = val));
    socketService.viewerStream.listen((val) {
      setState(() {
        viewerMsg = val;
        viewersCount++;
      });
      Future.delayed(Duration(seconds: 2), () {
        if (mounted) setState(() => viewerMsg = "");
      });
    });

    if (widget.isYouTube) _initYouTube();
    else _initMP4();
  }

  void _initYouTube() {
    final id = YoutubePlayer.convertUrlToId(widget.videoUrl) ?? "";
    youtubeController = YoutubePlayerController(
      initialVideoId: id,
      flags: YoutubePlayerFlags(autoPlay: true, enableCaption: false),
    );
    setState(() => loading = false);
  }

  void _initMP4() async {
    try {
      mp4Controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await mp4Controller!.initialize();
      mp4Controller!.play();
      setState(() => loading = false);

      mp4Controller!.addListener(() {
        if (!mounted) return;

        setState(() {
          isBuffering = mp4Controller!.value.isBuffering;
        });

        if (mp4Controller!.value.isPlaying) socketService.sendPlayback("playing");
        else socketService.sendPlayback("paused");


        if (mp4Controller!.value.hasError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Playback Error: ${mp4Controller!.value.errorDescription}')),
          );
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load video: $e')),
      );
    }
  }

  void _togglePlayPause() {
    if (widget.isYouTube) {
      if (youtubeController!.value.isPlaying) youtubeController!.pause();
      else youtubeController!.play();
    } else {
      if (mp4Controller!.value.isPlaying) mp4Controller!.pause();
      else mp4Controller!.play();
    }
  }

  void _seekTo(Duration position) {
    if (widget.isYouTube) {
      youtubeController!.seekTo(position);
    } else {
      mp4Controller!.seekTo(position);
    }
  }

  void _toggleFullscreen() {
    if (widget.isYouTube) {
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    }
  }

  @override
  void dispose() {
    mp4Controller?.dispose();
    youtubeController?.dispose();
    socketService.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Video Player")),
      body: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 250,
                color: Colors.black,
                child: loading
                    ? Center(child: CircularProgressIndicator())
                    : widget.isYouTube
                    ? YoutubePlayer(controller: youtubeController!)
                    : MP4PlayerWidget(controller: mp4Controller!),
              ),
              if (isBuffering)
                const Positioned.fill(
                  child: Center(child: CircularProgressIndicator(color: Colors.white)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  children: [
                    const Text(
                      "Likes: ",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text("$likeCount", style: const TextStyle(fontSize: 16)),
                  ],
                ),
                Row(
                  children: [
                    const Text(
                      "Views: ",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text("$viewersCount", style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
          if (viewerMsg.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(viewerMsg, style: const TextStyle(color: Colors.green)),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text("Socket: $socketStatus"),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.replay_10),
                onPressed: () {
                  _seekTo(Duration(seconds: (mp4Controller?.value.position.inSeconds ?? 0) - 10));
                },
              ),
              IconButton(
                icon: Icon(
                  (widget.isYouTube
                      ? youtubeController!.value.isPlaying
                      : mp4Controller?.value.isPlaying ?? false)
                      ? Icons.pause
                      : Icons.play_arrow,
                  size: 30,
                ),
                onPressed: _togglePlayPause,
              ),
              IconButton(
                icon: const Icon(Icons.forward_10),
                onPressed: () {
                  _seekTo(Duration(seconds: (mp4Controller?.value.position.inSeconds ?? 0) + 10));
                },
              ),
              IconButton(
                icon: const Icon(Icons.fullscreen),
                onPressed: _toggleFullscreen,
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => socketService.sendLike(),
            child: const Text("Like"),
          ),
        ],
      ),
    );
  }
}
