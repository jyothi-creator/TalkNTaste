import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'cooking_mode_screen.dart';

class RecipePreviewScreen extends StatefulWidget {
  final dynamic recipe;

  const RecipePreviewScreen({
    super.key,
    required this.recipe,
  });

  @override
  State<RecipePreviewScreen> createState() => _RecipePreviewScreenState();
}

class _RecipePreviewScreenState extends State<RecipePreviewScreen> {
  final FlutterTts _tts = FlutterTts();
  bool _spoken = false;

  @override
  void initState() {
    super.initState();
    _speakWelcome();
  }

  Future<void> _speakWelcome() async {
    if (_spoken) return;
    _spoken = true;

    await _tts.stop();
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);

    await _tts.speak(
      "Here’s the recipe and ingredients for ${widget.recipe.title ?? 'this dish'}. "
      "When ready, tap Cook Step-by-Step below.",
    );
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> steps = _extractSteps(widget.recipe.steps);
    final List<String> ingredients =
        _extractFlatIngredients(widget.recipe.ingredients);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe.title ?? 'Recipe'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =======================
            // RECIPE STEPS (PRIMARY)
            // =======================
            const Text(
              "Recipe",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            if (steps.isEmpty)
              const Text(
                "No steps available.",
                style: TextStyle(fontSize: 14),
              )
            else
              ...steps.asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        "${entry.key + 1}. ${entry.value}",
                        style: const TextStyle(
                          fontSize: 15,              // one size smaller
                          fontWeight: FontWeight.w600, // bold
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),

            const SizedBox(height: 20),

            // =======================
            // INGREDIENTS (REFERENCE)
            // =======================
            const Text(
              "Ingredients",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            if (ingredients.isEmpty)
              const Text(
                "No ingredients found.",
                style: TextStyle(fontSize: 13),
              )
            else
              ...ingredients.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    "• $item",
                    style: const TextStyle(
                      fontSize: 13, // smaller than steps
                      height: 1.25,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 28),

            // =======================
            // START COOKING
            // =======================
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CookingModeScreen(
                        recipe: widget.recipe,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Cook Step-by-Step",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =======================
  // HELPERS
  // =======================

  static List<String> _extractSteps(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) {
      return raw
          .map((e) => e.toString())
          .where((s) => s.trim().isNotEmpty)
          .toList();
    }
    return [];
  }

  static List<String> _extractFlatIngredients(dynamic raw) {
    if (raw == null) return [];

    // Old format: List<String>
    if (raw is List) {
      return raw
          .map((e) => e.toString())
          .where((s) => s.trim().isNotEmpty)
          .toList();
    }

    // New format: Map<String, List>
    if (raw is Map) {
      return raw.values
          .expand((v) => (v as List).map((e) => e.toString()))
          .where((s) => s.trim().isNotEmpty)
          .toList();
    }

    return [];
  }
}
