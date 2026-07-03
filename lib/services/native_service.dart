import 'package:flutter/services.dart';
import 'dart:async';

class NativeService {
  static const MethodChannel _channel = MethodChannel('vloit_ai/native');

  static const EventChannel _event = EventChannel("vloit_ai/screen_capture");

  static Stream<String> get onImageCaptured =>
      _event.receiveBroadcastStream().cast<String>();

  static Future<String> testNative() async {
    final result = await _channel.invokeMethod<String>('testNative');
    return result ?? "Tidak ada balasan";
  }

  static Future<void> showBubble() async {
    await _channel.invokeMethod('showBubble');
  }

  static Future<void> hideBubble() async {
    await _channel.invokeMethod("hideBubble");
  }

  static Future<bool> isBubbleRunning() async {
    return await _channel.invokeMethod("isBubbleRunning");
  }

  static Future<void> requestScreenCapture() async {
    await _channel.invokeMethod("requestScreenCapture");
  }

  static Future<void> closeFloatingChat() async {
    await _channel.invokeMethod("closeFloatingChat");
  }
}
