import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? socket;

  Future<bool> connect(String serverUrl) async {
    final completer = Completer<bool>();

    try {
      socket = IO.io(
        serverUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .build(),
      );

      socket!.onConnect((_) {
        if (!completer.isCompleted) {
          print("✅ Connected to backend");
          completer.complete(true);
        }
      });

      socket!.onConnectError((err) {
        if (!completer.isCompleted) {
          print("❌ Connection error: $err");
          completer.complete(false);
        }
      });

      socket!.onError((err) {
        if (!completer.isCompleted) {
          print("❌ Socket error: $err");
          completer.complete(false);
        }
      });

      socket!.connect();

      // ⏳ wait for connection result
      return await completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print("❌ Connection timeout");
          return false;
        },
      );
    } catch (e) {
      print("❌ Connection failed: $e");
      return false;
    }
  }

  void triggerSOS(int userId) {
    if (socket == null || !socket!.connected) {
      print("❌ Not connected to server");
      return;
    }

    socket!.emit("SOS_TRIGGERED", {
      "userId": userId,
      "time": DateTime.now().toIso8601String(),
    });
  }

  void disconnect() {
    socket?.disconnect();
  }
}
