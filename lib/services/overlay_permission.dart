import 'dart:io';

import 'package:flutter/services.dart';

class OverlayPermission {
  static const MethodChannel _channel = MethodChannel("vloit_ai/native");

  static Future<bool> checkPermission() async {
    if (!Platform.isAndroid) return true;

    return await _channel.invokeMethod("checkOverlayPermission");
  }

  static Future<void> requestPermission() async {
    if (!Platform.isAndroid) return;

    await _channel.invokeMethod("requestOverlayPermission");
  }
}
