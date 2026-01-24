import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';
import 'recipe_preview_screen.dart';


class RecipeLibraryScreen extends StatefulWidget {
  const RecipeLibraryScreen({super.key});

  @override
  State<RecipeLibraryScreen> createState() => _RecipeLibraryScreenState();
}

class _RecipeLibraryScreenState extends State<RecipeLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();

  Stream<List<Recipe>> _recipeStream() {
    return FirebaseFirestore.instance
        .collection('families')
        .doc('jyothi_family')
        .collection('recipes')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((d) => Recipe.fromFirestore(d)).toList(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Library')),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: StreamBuilder<List<Recipe>>(
              stream: _recipeStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: Text(
                      'Loading recipes…',
                      style: TextStyle(color: Colors.black54),
                    ),
                  );
                }

                final query = _searchController.text.toLowerCase();
                final recipes = snapshot.data!
                    .where((r) => r.title.toLowerCase().contains(query))
                    .toList();

                if (recipes.isEmpty) {
                  return const Center(
                    child: Text(
                      'No recipes found',
                      style: TextStyle(color: Colors.black54),
                    ),
                  );
                }

                return _buildGrid(context, recipes);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// =====================
  /// SEARCH BAR (LIGHT)
  /// =====================
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search recipes',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  /// =====================
  /// GRID — SMALLER + BRIGHTER
  /// =====================
  Widget _buildGrid(BuildContext context, List<Recipe> recipes) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width < 360 ? 2 : 3;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.35, // 🔽 smaller, more tiles
      ),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          splashColor: Colors.orange.withOpacity(0.15),
          highlightColor: Colors.orange.withOpacity(0.08),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RecipePreviewScreen(recipe: recipe),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.orange.shade50, // 🌤 brighter
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.orange.shade100,
                width: 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Center(
              child: Text(
                recipe.title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5, // 🔽 smaller text
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
