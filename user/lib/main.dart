import 'package:flutter/material.dart';
import 'screens/server_config_screen.dart';
import 'screens/sos_screen.dart';
import 'services/local_storage.dart';
import 'services/socket_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final serverUrl = await LocalStorage.getServerUrl();
  bool connected = false;

  if (serverUrl != null) {
    connected = await SocketService().connect(serverUrl);
  }

  runApp(MyApp(isConfigured: connected));
}

class MyApp extends StatelessWidget {
  final bool isConfigured;
  const MyApp({super.key, required this.isConfigured});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isConfigured ? SosScreen() : ServerConfigScreen(),
    );
  }
}
