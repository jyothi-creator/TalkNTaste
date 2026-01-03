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

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text("Cooking Mode"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),

          Text(
            _isLastStep
                ? "Finished"
                : "Step ${currentStepIndex + 1} of $totalSteps",
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 24),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                child: Text(
                  _isLastStep
                      ? "All done!\nEnjoy your homemade meal 🍽️"
                      : widget.recipe.steps[currentStepIndex],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: _isLastStep ? 20 : 18,
                    height: 1.4,
                    fontWeight:
                        _isLastStep ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  icon: const Icon(Icons.shopping_basket_outlined),
                  tooltip: "Ingredients",
                  onPressed: _showIngredients,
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

                IconButton(
                  icon: const Icon(Icons.more_horiz),
                  tooltip: "Menu",
                  onPressed: _showMenu,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /* ─────────────────────────────
     INGREDIENTS & MENU
  ───────────────────────────── */

  void _showIngredients() {
    _tts.stop();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Ingredients",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ...widget.recipe.ingredients.map(
                (ingredient) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text("• $ingredient"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMenu() {
    _tts.stop();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.restart_alt),
                title: const Text("Restart Cooking"),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    currentStepIndex = 0;
                    _welcomeSpoken = false;
                  });
                  _speakWelcome();
                },
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text("Back to Home"),
                onTap: () {
                  Navigator.pop(context);
                  _goHome();
                },
              ),
            ],
          ),
        );
      },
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
