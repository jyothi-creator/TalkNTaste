import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/recipe.dart';
import '../widgets/technique_chip.dart';
import 'technique_detail_screen.dart';

class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;

  const CookingModeScreen({
    super.key,
    required this.recipe,
  });

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  final FlutterTts _tts = FlutterTts();

  int _currentStepIndex = 0;
  bool _spokenFlavorBoostLine = false;

  @override
  void initState() {
    super.initState();
    _initTtsAndSpeakIntro();
  }

  Future<void> _initTtsAndSpeakIntro() async {
    // Keep this lightweight; do not disrupt existing flow.
    // If your app already configures voice/rate elsewhere, this will still work.
    try {
      await _tts.setSpeechRate(0.47);
      await _tts.setPitch(1.0);

      if (widget.recipe.techniqueId != null && !_spokenFlavorBoostLine) {
        _spokenFlavorBoostLine = true;
        await _tts.speak("The Flavor Boost enhances the aroma significantly");
      }
    } catch (_) {
      // Intentionally ignore TTS setup errors to avoid breaking cooking flow.
    }
  }

  Future<void> _speakCurrentStep() async {
    try {
      final steps = widget.recipe.steps;
      if (steps.isEmpty) return;
      final text = steps[_currentStepIndex];
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // ignore
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.recipe.steps;
    final totalSteps = steps.length;
    final stepNumber = (_currentStepIndex + 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe.title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =======================
              // HEADER ROW: Step counter + Flavor Boost chip
              // =======================
              Row(
                children: [
                  Expanded(
                    child: Text(
                      totalSteps == 0
                          ? "No steps"
                          : "Step $stepNumber of $totalSteps",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  if (widget.recipe.techniqueId != null)
                    TechniqueChip(
                      label: "Flavor Boost",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TechniqueDetailScreen(
                               familyId: 'jyothi_family',
			       techniqueId: widget.recipe.techniqueId!,
			       recipeTitle: widget.recipe.title,
			     
			      
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // =======================
              // STEP BODY CARD
              // =======================
              if (totalSteps == 0)
                const Expanded(
                  child: Center(
                    child: Text(
                      "No steps found for this recipe.",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orangeAccent.shade100),
                        ),
                        child: Text(
                          steps[_currentStepIndex],
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // =======================
                      // INGREDIENTS (COLLAPSIBLE) — premium + non-intrusive
                      // =======================
                      Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                        ),
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          childrenPadding: const EdgeInsets.only(bottom: 8),
                          title: const Text(
                            "Ingredients",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          children: [
                            if (widget.recipe.ingredients.isEmpty)
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "No ingredients found.",
                                  style: TextStyle(fontSize: 13),
                                ),
                              )
                            else
                              ...widget.recipe.ingredients.map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      "• $item",
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.25,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // =======================
                      // NAVIGATION ROW
                      // =======================
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _currentStepIndex > 0
                                  ? () {
                                      setState(() {
                                        _currentStepIndex--;
                                      });
                                      _speakCurrentStep();
                                    }
                                  : null,
                              child: const Text("Previous"),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _currentStepIndex < totalSteps - 1
                                  ? () {
                                      setState(() {
                                        _currentStepIndex++;
                                      });
                                      _speakCurrentStep();
                                    }
                                  : null,
                              child: const Text("Next"),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // =======================
                      // Voice control (minimal)
                      // =======================
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: totalSteps == 0 ? null : _speakCurrentStep,
                          child: const Text("🔊 Read this step"),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
