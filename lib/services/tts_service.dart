import 'package:flutter/services.dart';

class TtsService {
  static const MethodChannel _channel = MethodChannel('native_tts');

  Future<void> init() async {
    // no-op: Android handles init
  }

  Future<void> speak(String text) async {
    await _channel.invokeMethod('speak', {
      'text': text,
    });
  }

  Future<void> stop() async {
    // Android TTS handles stop internally
  }
}
