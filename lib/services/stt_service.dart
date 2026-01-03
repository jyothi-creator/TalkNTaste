import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SttService {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;

  /// Initializes speech recognition AND requests mic permission
  Future<bool> init() async {
    // 🔑 Explicit microphone permission request
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      return false;
    }

    _initialized = await _speech.initialize(
      onStatus: (status) {
        // debugPrint("STT status: $status");
      },
      onError: (error) {
        // debugPrint("STT error: $error");
      },
    );

    return _initialized;
  }

  bool get isAvailable => _initialized;

  /// Push-to-talk: listens ONCE, then stops
  void listen(Function(String command) onResult) {
    if (!_initialized) return;

    _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          final text = result.recognizedWords.trim().toLowerCase();
          if (text.isNotEmpty) {
            onResult(text);
          }
        }
      },
      listenFor: const Duration(seconds: 6),
      pauseFor: const Duration(seconds: 2),
      cancelOnError: true,
      listenMode: ListenMode.confirmation,
    );
  }

  void stop() {
    _speech.stop();
  }
}
