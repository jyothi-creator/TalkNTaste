import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceAssistant {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _stt = stt.SpeechToText();

  bool _ready = false;

  Future<void> init() async {
    _ready = await _stt.initialize();
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.48);
  }

  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> listen(void Function(String) onResult) async {
    if (!_ready) return;

    await _stt.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords.toLowerCase());
        }
      },
    );
  }

  void stopListening() {
    _stt.stop();
  }
}
