import 'package:flutter/foundation.dart';
import 'stt_service.dart';
import 'tts_service.dart';

enum AssistantAction {
  none,
  goHome,
  goToIngredients,
  startCooking,
}

class AssistantService {
  final SttService stt;
  final TtsService tts;

  List<String> steps = [];
  int currentStep = 0;

  VoidCallback? onStepChanged;

  bool _sessionActive = false;
  bool _isListening = false;
  bool _isSpeaking = false;

  int _sessionId = 0; // prevents stale callbacks

  AssistantService(this.stt, this.tts);

  // ===============================
  // PUBLIC STATE (UI USES THIS)
  // ===============================

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;

  // ===============================
  // HARD RESET (NAVIGATION / RECIPE CHANGE)
  // ===============================

  void reset() {
    debugPrint("🛑 Assistant reset");

    _sessionActive = false;
    _isListening = false;
    _isSpeaking = false;
    _sessionId++;

    currentStep = 0;
    steps = [];

    stt.stop();
    tts.stop();
  }

  // ===============================
  // SET RECIPE STEPS
  // ===============================

  void setSteps(List<String> cookingSteps) {
    reset();
    steps = cookingSteps;
  }

  // ===============================
  // BUTTON CONTROLS
  // ===============================

  Future<void> nextStep() async {
    if (!_sessionActive) return;
    await _advanceStep();
  }

  Future<void> repeatStep() async {
    if (!_sessionActive) return;
    await _speakCurrentStep();
  }

  // ===============================
  // MANUAL MIC (PUSH-TO-TALK)
  // ===============================

  Future<void> listenOnce({
    required VoidCallback onDone,
    required void Function(AssistantAction action) onNavigate,
  }) async {
    if (_isListening || _isSpeaking) return;

    final int localSession = _sessionId;
    _isListening = true;

    stt.listen((command) async {
      stt.stop();
      _isListening = false;

      if (localSession != _sessionId) return;

      final text = _normalize(command);
      debugPrint("🎤 Heard: $text");

      await _handleCommand(text, onNavigate, localSession);
      onDone();
    });
  }

  // ===============================
  // COMMAND PARSING
  // ===============================

  Future<void> _handleCommand(
    String text,
    void Function(AssistantAction action) onNavigate,
    int localSession,
  ) async {
    if (localSession != _sessionId) return;

    if (text.contains("ingredient")) {
      await _speak("Showing ingredients.", localSession);
      onNavigate(AssistantAction.goToIngredients);
      return;
    }

    if (text.contains("home") || text.contains("menu")) {
      reset();
      onNavigate(AssistantAction.goHome);
      return;
    }

    if (text.contains("start") || text.contains("cook")) {
      _sessionActive = true;
      currentStep = 0;

      await _speak("Let's cook.", localSession);
      onNavigate(AssistantAction.startCooking);

      await _speakCurrentStep();
      return;
    }

    if (!_sessionActive) return;

    if (text.contains("next")) {
      await _advanceStep();
      return;
    }

    if (text.contains("repeat")) {
      await _speakCurrentStep();
      return;
    }

    await _speak("Say next or repeat.", localSession);
  }

  // ===============================
  // STEP HANDLING
  // ===============================

  Future<void> _advanceStep() async {
    if (!_sessionActive) return;

    if (currentStep < steps.length - 1) {
      currentStep++;
      onStepChanged?.call();
      await _speakCurrentStep();
    } else {
      await _speak("Recipe complete.", _sessionId);
      _sessionActive = false;
    }
  }

  Future<void> _speakCurrentStep() async {
    if (!_sessionActive || steps.isEmpty) return;

    final int localSession = _sessionId;

    await _speak(
      "Step ${currentStep + 1}. ${steps[currentStep]}",
      localSession,
    );

    if (currentStep == 0) {
      await _speak("Say next when ready.", localSession);
    }
  }

  // ===============================
  // SAFE SPEAK (NO OVERLAP)
  // ===============================

  Future<void> _speak(String text, int localSession) async {
    if (localSession != _sessionId) return;

    _isSpeaking = true;
    await tts.speak(text);
    _isSpeaking = false;
  }

  // ===============================
  // NORMALIZATION
  // ===============================

  String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .trim();
  }
}
