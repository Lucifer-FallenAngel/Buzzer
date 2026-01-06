import 'package:flutter/services.dart';

class NativeBridge {
  static const MethodChannel _channel = MethodChannel('sos_popup_channel');

  static Future<void> startService(String url) async {
    await _channel.invokeMethod("startService", {"url": url});
  }
}
