import 'package:flutter/material.dart';
import 'screens/server_config_screen.dart';
import 'services/local_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final serverUrl = await LocalStorage.getServerUrl();

  runApp(MyApp(hasUrl: serverUrl != null));
}

class MyApp extends StatelessWidget {
  final bool hasUrl;
  const MyApp({super.key, required this.hasUrl});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: hasUrl ? const SizedBox.shrink() : const ServerConfigScreen(),
    );
  }
}
