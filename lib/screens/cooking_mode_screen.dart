import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/recipe.dart';

class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;

  const CookingModeScreen({super.key, required this.recipe});

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  late FlutterTts _tts;
  int currentStepIndex = 0;
  bool _welcomeSpoken = false;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _configureTts();
      _speakWelcome();
    });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  /* ─────────────────────────────
     TTS CONFIG
  ───────────────────────────── */

  Future<void> _configureTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.05);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);

    _tts.setCompletionHandler(() {
      if (!_welcomeSpoken) {
        _welcomeSpoken = true;
        _speakCurrentStep();
      }
    });
  }

  void _speakWelcome() {
    _tts.stop();
    _tts.speak(
      "Alright, let’s get cooking. I’ll guide you step by step.",
    );
  }

  void _speakCurrentStep() {
    _tts.stop();

    if (currentStepIndex < widget.recipe.steps.length) {
      _tts.speak(widget.recipe.steps[currentStepIndex]);
    } else {
      _tts.speak("All done! Enjoy your homemade meal.");
    }
  }

  /* ─────────────────────────────
     STEP-AWARE INGREDIENT LOGIC
  ───────────────────────────── */

  List<int>? _ingredientsForCurrentStep() {
    if (currentStepIndex >= widget.recipe.steps.length) return null;

    final step =
        widget.recipe.steps[currentStepIndex].toLowerCase();

    // Matches: "first 2 ingredients", "first 4 ingredients"
    final match =
        RegExp(r'first\s+(\d+)').firstMatch(step);

    if (match != null) {
      final count = int.tryParse(match.group(1)!);
      if (count != null && count > 0) {
        return List.generate(
          count,
          (index) => index,
        );
      }
    }

    // Fallback: highlight all ingredients
    return null;
  }

  /* ─────────────────────────────
     STEP CONTROL
  ───────────────────────────── */

  void _nextStep() {
    if (currentStepIndex < widget.recipe.steps.length) {
      setState(() {
        currentStepIndex++;
      });
      _speakCurrentStep();
    }
  }

  void _previousStep() {
    if (currentStepIndex > 0) {
      setState(() {
        currentStepIndex--;
      });
      _speakCurrentStep();
    }
  }

  bool get _isLastStep =>
      currentStepIndex == widget.recipe.steps.length;

  /* ─────────────────────────────
     UI
  ───────────────────────────── */

  @override
  Widget build(BuildContext context) {
    final totalSteps = widget.recipe.steps.length;
    final highlightedIngredients =
        _ingredientsForCurrentStep();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text("Cooking Mode"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          /* STEP HEADER */
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLastStep
                      ? "Finished"
                      : "Step ${currentStepIndex + 1} of $totalSteps",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isLastStep
                      ? "All done! Enjoy your homemade meal 🍽️"
                      : widget.recipe.steps[currentStepIndex],
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          /* INGREDIENTS PANEL */
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Ingredients",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount:
                          widget.recipe.ingredients.length,
                      itemBuilder: (context, index) {
                        final isHighlighted =
                            highlightedIngredients == null ||
                                highlightedIngredients
                                    .contains(index);

                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: 8),
                          child: Text(
                            "• ${widget.recipe.ingredients[index]}",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isHighlighted
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isHighlighted
                                  ? Colors.black
                                  : Colors.black45,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          /* CONTROLS */
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: "Previous",
                  onPressed:
                      currentStepIndex > 0 && !_isLastStep
                          ? _previousStep
                          : null,
                ),
                IconButton(
                  icon: Icon(
                    _isLastStep
                        ? Icons.home_outlined
                        : Icons.arrow_forward,
                  ),
                  tooltip:
                      _isLastStep ? "Back to Home" : "Next",
                  onPressed:
                      _isLastStep ? _goHome : _nextStep,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _goHome() {
    _tts.stop();
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
      (route) => false,
    );
  }
}
