import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/recipe.dart';
import 'recipe_preview_screen.dart';

class RecipeLibraryScreen extends StatefulWidget {
  final String familyId;

  const RecipeLibraryScreen({
    super.key,
    required this.familyId,
  });

  @override
  State<RecipeLibraryScreen> createState() => _RecipeLibraryScreenState();
}

class _RecipeLibraryScreenState extends State<RecipeLibraryScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final recipesRef = FirebaseFirestore.instance
        .collection('families')
        .doc(widget.familyId)
        .collection('recipes');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search recipes',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  isDense: true,
                ),
                onChanged: (v) => setState(() {
                  searchQuery = v.toLowerCase();
                }),
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: recipesRef.orderBy('title').snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final allRecipes = snap.data!.docs
                      .map((d) => Recipe.fromFirestore(d))
                      .where((r) =>
                          r.title.toLowerCase().contains(searchQuery))
                      .toList();

                  final quickPicks = allRecipes.take(6).toList();
                  final vegRecipes = allRecipes
                      .where((r) => r.diet == 'vegetarian')
                      .toList();
                  final nonVegRecipes = allRecipes
                      .where((r) => r.diet == 'non_veg')
                      .toList();

                  return ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      _section(
                        title: '⭐ Quick Picks',
                        recipes: quickPicks,
                        theme: theme,
                      ),
                      _section(
                        title: '🥦 Veg',
                        recipes: vegRecipes,
                        theme: theme,
                      ),
                      _section(
                        title: '🍗 Non-Veg',
                        recipes: nonVegRecipes,
                        theme: theme,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required List<Recipe> recipes,
    required ThemeData theme,
  }) {
    if (recipes.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recipes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.18,
            ),
            itemBuilder: (context, i) {
              return _recipeCard(recipes[i], theme);
            },
          ),
        ],
      ),
    );
  }

  Widget _recipeCard(Recipe recipe, ThemeData theme) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipePreviewScreen(recipe: recipe),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10), // 🔽 reduced
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              recipe.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.15, // 🔽 tighter
              ),
            ),

            const Spacer(),

            // Appliance label
            Text(
              recipe.appliance.replaceAll('_', ' '),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: Colors.black45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
