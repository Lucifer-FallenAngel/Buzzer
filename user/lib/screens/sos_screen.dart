import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class SosScreen extends StatelessWidget {
  final int userId = 1; // demo user

  SosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: GestureDetector(
          onTap: () {
            SocketService().triggerSOS(userId);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("🚨 SOS Sent"),
                backgroundColor: Colors.red,
              ),
            );
          },
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                "SOS",
                style: TextStyle(
                  fontSize: 48,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
