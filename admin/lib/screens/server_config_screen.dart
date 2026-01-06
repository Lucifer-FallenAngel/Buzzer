import 'package:flutter/material.dart';
import '../services/local_storage.dart';
import '../method_channel.dart';

class ServerConfigScreen extends StatefulWidget {
  const ServerConfigScreen({super.key});

  @override
  State<ServerConfigScreen> createState() => _ServerConfigScreenState();
}

class _ServerConfigScreenState extends State<ServerConfigScreen> {
  final controller = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> saveAndStart() async {
    setState(() {
      loading = true;
      error = null;
    });

    final url = controller.text.trim();
    if (!url.startsWith("http")) {
      setState(() {
        error = "Invalid URL";
        loading = false;
      });
      return;
    }

    await LocalStorage.saveServerUrl(url);
    await NativeBridge.startService(url);

    if (mounted) {
      Navigator.of(context).pop();
    }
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
              "Enter Admin Server URL",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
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
              onPressed: loading ? null : saveAndStart,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Start Admin Service"),
            ),
          ],
        ),
      ),
    );
  }
}
