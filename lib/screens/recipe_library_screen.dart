import 'package:flutter/material.dart';
import '../models/recipe.dart';
import 'ingredients_screen.dart';

class RecipeLibraryScreen extends StatelessWidget {
  const RecipeLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // MVP sample data (replace with Firestore later)
    final List<Recipe> recipes = _sampleRecipes;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text("Recipe Library"),
        centerTitle: true,
      ),
      body: recipes.isEmpty
          ? const Center(
              child: Text(
                "No recipes yet",
                style: TextStyle(color: Colors.black54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => IngredientsScreen(recipe: recipe),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.restaurant_menu,
                          size: 32,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            recipe.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/* ──────────────────────────────────────────────
   SAMPLE DATA (MVP ONLY)
   Replace with DB / Firestore later
────────────────────────────────────────────── */

final List<Recipe> _sampleRecipes = [
  Recipe(
    title: "Vegetable Upma",
    ingredients: [
      "1 cup semolina (rava)",
      "2 cups water",
      "1 onion, chopped",
      "1 carrot, chopped",
      "1 tsp mustard seeds",
      "Curry leaves",
      "Salt to taste",
    ],
    steps: [
      "Heat oil in a pan and add mustard seeds.",
      "Add onions and sauté until translucent.",
      "Add vegetables and cook for 2 minutes.",
      "Add water and salt, bring to a boil.",
      "Slowly add rava while stirring.",
      "Cook until thick and soft.",
    ],
  ),
  Recipe(
    title: "Simple Dal",
    ingredients: [
      "1 cup toor dal",
      "3 cups water",
      "1 onion, chopped",
      "2 cloves garlic",
      "1 tsp turmeric",
      "Salt to taste",
    ],
    steps: [
      "Wash and pressure cook the dal.",
      "Heat oil and sauté garlic and onion.",
      "Add cooked dal, turmeric, and salt.",
      "Simmer for 10 minutes.",
    ],
  ),
];
