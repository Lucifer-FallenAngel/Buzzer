import 'package:flutter/material.dart';
import '../services/local_storage.dart';
import '../services/socket_service.dart';
import 'sos_screen.dart';

class ServerConfigScreen extends StatefulWidget {
  const ServerConfigScreen({super.key});

  @override
  State<ServerConfigScreen> createState() => _ServerConfigScreenState();
}

class _ServerConfigScreenState extends State<ServerConfigScreen> {
  final TextEditingController _controller = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> connect() async {
    setState(() {
      loading = true;
      error = null;
    });

    final url = _controller.text.trim();

    final connected = await SocketService().connect(url);

    if (connected) {
      await LocalStorage.saveServerUrl(url);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SosScreen()),
      );
    } else {
      setState(() {
        error = "Unable to connect. Check ngrok URL.";
      });
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Enter ngrok Server URL",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "https://xxxx.ngrok-free.app",
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : connect,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Connect"),
            ),
          ],
        ),
      ),
    );
  }
}
