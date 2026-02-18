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
  bool _voiceOn = true;

  @override
  void initState() {
    super.initState();
    _configureTts();
    _speakWelcome();
  }

  Future<void> _configureTts() async {
    try {
      await _tts.setSpeechRate(0.47);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}
  }

  // ─────────────────────────
  // VOICE
  // ─────────────────────────

  Future<void> _speakWelcome() async {
    if (!_voiceOn) return;
    try {
      await _tts.stop();
      await _tts.speak(
        "Let's cook ${widget.recipe.title}. Tap next when you're ready.",
      );
    } catch (_) {}
  }

  Future<void> _speakCurrentStep() async {
    if (!_voiceOn) return;
    try {
      await _tts.stop();
      await _tts.speak(widget.recipe.steps[_currentStepIndex]);
    } catch (_) {}
  }

  Future<void> _speakCompletion() async {
    try {
      await _tts.stop();
      await _tts.speak(
        "You're all done. Enjoy your home cooked ${widget.recipe.title}.",
      );
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {}
  }

  Future<void> _stopVoice() async {
    try {
      await _tts.stop();
    } catch (_) {}
    setState(() => _voiceOn = false);
  }

  void _startVoiceFromHere() {
    setState(() => _voiceOn = true);
    _speakCurrentStep();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  // ─────────────────────────
  // UI
  // ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final steps = widget.recipe.steps;
    final totalSteps = steps.length;
    final stepNumber = _currentStepIndex + 1;
    final isLastStep =
        totalSteps > 0 && _currentStepIndex == totalSteps - 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cooking Mode"),
      ),
      body: SafeArea(
        child: totalSteps == 0
            ? const Center(
                child: Text(
                  "No steps found for this recipe.",
                  style: TextStyle(fontSize: 14),
                ),
              )
            : Column(
                children: [

                  // ─────────────────────────
                  // HEADER
                  // ─────────────────────────
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.recipe.title,
                          maxLines: 2,
                          overflow:
                              TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight:
                                    FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Step $stepNumber of $totalSteps",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                      FontWeight.w700,
                                ),
                              ),
                            ),
                            if (widget.recipe
                                    .techniqueId !=
                                null)
                              TechniqueChip(
                                label: "Flavor Boost",
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TechniqueDetailScreen(
                                        techniqueId:
                                            widget
                                                .recipe
                                                .techniqueId!,
                                        recipeTitle:
                                            widget
                                                .recipe
                                                .title,
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ─────────────────────────
                  // STEP CARD (EXPANDED)
                  // ─────────────────────────
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(
                              horizontal: 16),
                      child: Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(
                                  16),
                          border: Border.all(
                            color: Colors.orangeAccent
                                .shade100,
                          ),
                        ),
                        child: SingleChildScrollView(
                          child: Text(
                            steps[_currentStepIndex],
                            style:
                                const TextStyle(
                              fontSize: 17,
                              fontWeight:
                                  FontWeight.w600,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ─────────────────────────
                  // INGREDIENTS (SCROLL SAFE)
                  // ─────────────────────────
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(
                            horizontal: 16),
                    child: ExpansionTile(
                      tilePadding:
                          EdgeInsets.zero,
                      title: const Text(
                        "Ingredients",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),
                      children: [
                        SizedBox(
                          height: 140,
                          child:
                              widget.recipe
                                      .ingredients
                                      .isEmpty
                                  ? const Align(
                                      alignment:
                                          Alignment
                                              .centerLeft,
                                      child: Padding(
                                        padding:
                                            EdgeInsets
                                                .only(
                                                bottom:
                                                    8),
                                        child: Text(
                                          "No ingredients found.",
                                          style:
                                              TextStyle(
                                                  fontSize:
                                                      13),
                                        ),
                                      ),
                                    )
                                  : ListView(
                                      children:
                                          widget
                                              .recipe
                                              .ingredients
                                              .map(
                                                (item) =>
                                                    Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          bottom:
                                                              8),
                                                  child:
                                                      Text(
                                                    "• $item",
                                                    style:
                                                        const TextStyle(
                                                      fontSize:
                                                          14,
                                                      height:
                                                          1.3,
                                                    ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                    ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ─────────────────────────
                  // NAVIGATION + VOICE
                  // ─────────────────────────
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(
                            16, 8, 16, 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child:
                                  OutlinedButton(
                                onPressed:
                                    _currentStepIndex >
                                            0
                                        ? () {
                                            setState(
                                                () {
                                              _currentStepIndex--;
                                            });
                                            if (_voiceOn)
                                              _speakCurrentStep();
                                          }
                                        : null,
                                child:
                                    const Text(
                                        "Previous"),
                              ),
                            ),
                            const SizedBox(
                                width: 12),
                            Expanded(
                              child:
                                  ElevatedButton(
                                onPressed:
                                    _currentStepIndex <
                                            totalSteps -
                                                1
                                        ? () {
                                            setState(
                                                () {
                                              _currentStepIndex++;
                                            });
                                            if (_voiceOn)
                                              _speakCurrentStep();
                                          }
                                        : () {
                                            _speakCompletion();
                                          },
                                child: Text(
                                    isLastStep
                                        ? "Finish"
                                        : "Next"),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                            height: 8),
                        SizedBox(
                          width:
                              double.infinity,
                          child: TextButton
                              .icon(
                            onPressed:
                                _voiceOn
                                    ? _stopVoice
                                    : _startVoiceFromHere,
                            icon: Icon(
                                _voiceOn
                                    ? Icons
                                        .mic_off
                                    : Icons
                                        .mic),
                            label: Text(
                                _voiceOn
                                    ? "Stop voice"
                                    : "Start voice"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
