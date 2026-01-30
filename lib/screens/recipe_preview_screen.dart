import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../widgets/technique_chip.dart';
import 'technique_detail_screen.dart';
import 'cooking_mode_screen.dart';

class RecipePreviewScreen extends StatelessWidget {
  final Recipe recipe;

  const RecipePreviewScreen({
    super.key,
    required this.recipe,
  });

  @override
  Widget build(BuildContext context) {
    final ingredients = recipe.ingredients;
    final steps = recipe.steps;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =======================
              // STEPS (PREVIEW)
              // =======================
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Text(
                      "Steps",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // ✅ Flavor Boost chip (compact, consistent)
                  if (recipe.techniqueId != null)
                    TechniqueChip(
                      label: "Flavor Boost",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TechniqueDetailScreen(
			      familyId: 'jyothi_family',
                              techniqueId: recipe.techniqueId!,   // String
			      recipeTitle: recipe.title,
			      
			      
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),

              if (steps.isEmpty)
                const Text(
                  "No steps found.",
                  style: TextStyle(fontSize: 13),
                )
              else
                ...steps.asMap().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          "${entry.key + 1}. ${entry.value}",
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),

              const SizedBox(height: 22),

              // =======================
              // INGREDIENTS
              // =======================
              const Text(
                "Ingredients",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),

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
                        fontSize: 13,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 26),

              // =======================
              // START COOKING
              // =======================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CookingModeScreen(recipe: recipe),
                      ),
                    );
                  },
                  child: const Text("Cook Step-by-Step"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
