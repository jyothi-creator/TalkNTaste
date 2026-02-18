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
        title: const Text(
          "Recipe",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─────────────────────────────────────────────
              // TITLE (smaller, bold, premium)
              // ─────────────────────────────────────────────
              Text(
                recipe.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18, // smaller than before
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  color: Color(0xFF1F1F1F),
                ),
              ),
              const SizedBox(height: 6),

              // Cuisine + Region
              Text(
                recipe.region != null
                    ? "${recipe.cuisine} · ${recipe.region}"
                    : recipe.cuisine,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),

              // ─────────────────────────────────────────────
              // Flavor Boost (moved UNDER title; no longer dominates Steps)
              // ─────────────────────────────────────────────
              if (recipe.techniqueId != null) ...[
                const SizedBox(height: 10),
                TechniqueChip(
                  label: "✨ Flavor Boost",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TechniqueDetailScreen(
                          techniqueId: recipe.techniqueId!,
                          recipeTitle: recipe.title,
                        ),
                      ),
                    );
                  },
                ),
              ],

              const SizedBox(height: 14),

              // ─────────────────────────────────────────────
              // META ROW
              // ─────────────────────────────────────────────
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _metaChip(
                    icon: Icons.schedule,
                    label: "${recipe.totalTimeMinutes} min",
                  ),
                  _metaChip(
                    icon: Icons.people_outline,
                    label: "${recipe.servings} servings",
                  ),
                  _metaChip(
                    icon: Icons.speed,
                    label: recipe.difficulty,
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ─────────────────────────────────────────────
              // DESCRIPTION
              // ─────────────────────────────────────────────
              if (recipe.description.isNotEmpty) ...[
                Text(
                  recipe.description,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 14),
              ],

              // ─────────────────────────────────────────────
              // NUTRITION (short label + explicitly estimated)
              // ─────────────────────────────────────────────
              if (recipe.nutrition != null)
                _buildNutritionCard(context, recipe.nutrition),

              const SizedBox(height: 14),

              // ─────────────────────────────────────────────
              // COOK BUTTON (RESTORED + NAV TO COOKING MODE)
              // ─────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: steps.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CookingModeScreen(recipe: recipe),
                            ),
                          );
                        },
                  child: const Text(
                    "Cook Step-by-Step",
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // ─────────────────────────────────────────────
              // STEPS (COLLAPSIBLE — RESTORED)
              // ─────────────────────────────────────────────
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  initiallyExpanded: true, // open by default (premium feel)
                  title: const Text(
                    "Steps",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  children: steps.isEmpty
                      ? const [
                          Padding(
                            padding: EdgeInsets.only(top: 6, bottom: 10),
                            child: Text(
                              "No steps available.",
                              style: TextStyle(fontSize: 13, color: Colors.black54),
                            ),
                          ),
                        ]
                      : steps
                          .asMap()
                          .entries
                          .map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${entry.key + 1}.",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),

              const SizedBox(height: 10),

              // ─────────────────────────────────────────────
              // INGREDIENTS (COLLAPSIBLE — KEEP)
              // ─────────────────────────────────────────────
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text(
                    "Ingredients",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  children: ingredients.isEmpty
                      ? const [
                          Padding(
                            padding: EdgeInsets.only(top: 6, bottom: 10),
                            child: Text(
                              "No ingredients found.",
                              style: TextStyle(fontSize: 13, color: Colors.black54),
                            ),
                          ),
                        ]
                      : ingredients
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                "• $item",
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.3,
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
      ),
    );
  }

  // ─────────────────────────────────────────────
  // META CHIP
  // ─────────────────────────────────────────────
  Widget _metaChip({
    required IconData icon,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[700]),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // NUTRITION CARD (compact title + "Est.")
  // ─────────────────────────────────────────────
  Widget _buildNutritionCard(
    BuildContext context,
    Map<String, dynamic>? nutrition,
  ) {
    if (nutrition == null) return const SizedBox();

    final perServing = nutrition['perServing'];
    if (perServing == null) return const SizedBox();

    return Card(
      elevation: 1.2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Est. Nutrition (Per Serving)",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _macro("Cal", "${perServing['calories'] ?? 0}"),
                _macro("Prot", "${perServing['protein_g'] ?? 0}g"),
                _macro("Carb", "${perServing['carbs_g'] ?? 0}g"),
                _macro("Fat", "${perServing['fat_g'] ?? 0}g"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _macro(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
