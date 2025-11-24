import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:async';

class SocketService {
  late IO.Socket socket;
  final StreamController<int> _likeController = StreamController<int>.broadcast();
  final StreamController<String> _viewerController = StreamController<String>.broadcast();
  final StreamController<String> _statusController = StreamController<String>.broadcast();

  Stream<int> get likeStream => _likeController.stream;
  Stream<String> get viewerStream => _viewerController.stream;
  Stream<String> get statusStream => _statusController.stream;

  void initSocket(String serverUrl) {
    socket = IO.io(
      serverUrl,
      IO.OptionBuilder().setTransports(["websocket"]).enableAutoConnect().build(),
    );

    socket.onConnect((_) {
      _statusController.add("Connected");
      socket.emit("join", {"room": "videoRoom"});
    });

    socket.onDisconnect((_) => _statusController.add("Disconnected"));

    socket.on("like", (data) => _likeController.add(data));
    socket.on("viewer", (data) => _viewerController.add("$data joined"));
  }

  void sendLike() => socket.emit("like");

  void sendPlayback(String status) => socket.emit("playback", {"status": status});

  void dispose() {
    _likeController.close();
    _viewerController.close();
    _statusController.close();
    socket.dispose();
  }
}
