import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'legal_screen.dart';
import '../models/recipe.dart';

class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;

  const CookingModeScreen({super.key, required this.recipe});

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  late FlutterTts flutterTts;
  int currentStepIndex = 0;
  bool _closingScheduled = false;
  bool _hasInitializedSpeech = false;

  @override
  void initState() {
    super.initState();

    flutterTts = FlutterTts();
    flutterTts.setLanguage('en-US');
    flutterTts.setSpeechRate(0.50);
    flutterTts.setPitch(1.02);
    flutterTts.setVolume(1.0);

    flutterTts.setCompletionHandler(() {
      if (_closingScheduled) {
        _closingScheduled = false;
        _speakClosingLine();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakCurrentStep();
    });
  }

  Future<void> _speakCurrentStep() async {
    if (widget.recipe.steps.isEmpty) return;

    await flutterTts.stop();

    setState(() {
      _hasInitializedSpeech = true;
    });

    final stepNumber = currentStepIndex + 1;
    final raw = widget.recipe.steps[currentStepIndex];
    final adapted = _adaptCookingLanguage(raw, currentStepIndex);

    final totalSteps = widget.recipe.steps.length;
    _closingScheduled = (currentStepIndex == totalSteps - 1);

    await flutterTts.speak(
      "Step $stepNumber. $adapted",
    );
  }

  Future<void> _speakClosingLine() async {
    await flutterTts.stop();
    await flutterTts.speak(
      "All done — enjoy! You're the chef.",
    );
  }

  void _nextStep() {
    final totalSteps = widget.recipe.steps.length;
    if (currentStepIndex >= totalSteps - 1) return;

    setState(() {
      currentStepIndex++;
    });
    _speakCurrentStep();
  }

  void _previousStep() {
    if (currentStepIndex <= 0) return;

    setState(() {
      currentStepIndex--;
    });
    _speakCurrentStep();
  }

  String _adaptCookingLanguage(String raw, int stepIndex) {
    String text = raw;

    // Normalize flame → heat
    text = text.replaceAll(
        RegExp(r'\blow flame\b', caseSensitive: false), 'low heat');
    text = text.replaceAll(
        RegExp(r'\bmedium flame\b', caseSensitive: false), 'medium heat');
    text = text.replaceAll(
        RegExp(r'\bhigh flame\b', caseSensitive: false), 'high heat');
    text = text.replaceAll(
        RegExp(r'\bmedium[- ]high flame\b', caseSensitive: false),
        'medium high heat');

    // Common Indian/recipe phrases → global cooking language
    text = text.replaceAll(
        RegExp(r'\buntil water is gone\b', caseSensitive: false),
        'until the moisture evaporates');
    text = text.replaceAll(
        RegExp(r'\buntil most of the water is gone\b', caseSensitive: false),
        'until most of the moisture evaporates');
    text = text.replaceAll(
        RegExp(r'\braw smell\b', caseSensitive: false),
        'until the raw smell is gone and the spices are cooked through');
    text = text.replaceAll(
        RegExp(r'\boil separates\b', caseSensitive: false),
        'until the oil releases from the masala');
    text = text.replaceAll(
        RegExp(r'\bsoft/tender\b', caseSensitive: false),
        'soft and tender');
    text = text.replaceAll(
        RegExp(r'\bsoft\b', caseSensitive: false), 'soft and tender');

    // Time normalization
    text = text.replaceAll(
        RegExp(r'\b1-2 min\b|\b1–2 min\b', caseSensitive: false),
        'a minute or two');
    text = text.replaceAll(
        RegExp(r'\b3-4 min\b|\b3–4 min\b', caseSensitive: false),
        'three to four minutes');

    // Guided + domestic tone
    text = text.replaceAll(
        RegExp(r'\buntil tender\b', caseSensitive: false),
        'until it becomes tender');
    text = text.replaceAll(
        RegExp(r'\buntil golden brown\b', caseSensitive: false),
        'until it turns golden and soft');

    // Ensure proper ending
    text = text.trim();
    if (!text.endsWith('.') && !text.endsWith('!') && !text.endsWith('?')) {
      text = '$text.';
    }

    // Add gentle sensory cue if appropriate
    final lower = text.toLowerCase();
    final looksStateBased = lower.contains('until') ||
        lower.contains('cook') ||
        lower.contains('simmer') ||
        lower.contains('brown') ||
        lower.contains('soft') ||
        lower.contains('tender');

    if (looksStateBased && !lower.contains("you'll")) {
      final cue = _sensoryCueFor(stepIndex);
      text = '$text $cue';
    }

    return text;
  }

  String _sensoryCueFor(int stepIndex) {
    if (stepIndex % 2 == 0) {
      return "You'll see it.";
    } else {
      return "You'll know it is ready.";
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSteps = widget.recipe.steps.length;
    final stepNumber = currentStepIndex + 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LegalScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              flutterTts.stop();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            // Yellow step bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE27A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Step $stepNumber of $totalSteps',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Step body card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Text(
                widget.recipe.steps[currentStepIndex],
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Ingredients header
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ingredients',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Ingredients scrollable card
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ScrollConfiguration(
                  behavior: const _BouncyScrollBehavior(),
                  child: ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    itemCount: widget.recipe.ingredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = widget.recipe.ingredients[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•  ',
                                style: TextStyle(fontSize: 14)),
                            Expanded(
                              child: Text(
                                ingredient,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Navigation buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed:
                      currentStepIndex > 0 ? () => _previousStep() : null,
                  child: const Text('Previous'),
                ),
                ElevatedButton(
                  onPressed: () => _nextStep(),
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BouncyScrollBehavior extends ScrollBehavior {
  const _BouncyScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}
