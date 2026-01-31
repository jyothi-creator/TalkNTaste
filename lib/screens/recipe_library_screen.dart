import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';
import '../screens/cooking_mode_screen.dart';

class RecipeLibraryScreen extends StatelessWidget {
  final String familyId;

  const RecipeLibraryScreen({
    super.key,
    required this.familyId,
  });

  @override
  Widget build(BuildContext context) {
    final recipesRef = FirebaseFirestore.instance
        .collection('families')
        .doc(familyId)
        .collection('recipes');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchBar(),
            const SizedBox(height: 20),

            // ─────────────────────────────────
            // Quick Picks
            // ─────────────────────────────────
            _buildSection(
              context,
              title: 'Quick Picks',
              iconWidget: const TwoToneSectionIcon(
                icon: Icons.star,
                primary: Color(0xFFF5B700), // warm gold
                accent: Color(0xFF6B7280),  // soft gray
              ),
              stream: recipesRef.limit(10).snapshots(),
            ),

            // ─────────────────────────────────
            // Vegetarian Picks
            // ─────────────────────────────────
            _buildSection(
              context,
              title: 'Vegetarian Picks',
              iconWidget: const TwoToneSectionIcon(
                icon: Icons.eco,
                primary: Color(0xFF2E7D32), // leaf green
                accent: Color(0xFFA5D6A7),  // soft sage
              ),
              stream: recipesRef.snapshots(),
              filter: (recipe) => _isVegetarian(recipe),
            ),

            // ─────────────────────────────────
            // Meat Picks
            // ─────────────────────────────────
            _buildSection(
              context,
              title: 'Meat Picks',
              iconWidget: const TwoToneSectionIcon(
                icon: Icons.restaurant,
                primary: Color(0xFF6D4C41), // deep umber
                accent: Color(0xFFD7CCC8),  // warm taupe
              ),
              stream: recipesRef.snapshots(),
              filter: (recipe) => !_isVegetarian(recipe),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Search Bar
  // ─────────────────────────────────────────────
  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search recipes',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Section Builder (Stream + Optional Filter)
  // ─────────────────────────────────────────────
  Widget _buildSection(
    BuildContext context, {
    required String title,
    required Widget iconWidget,
    required Stream<QuerySnapshot<Map<String, dynamic>>> stream,
    bool Function(Recipe recipe)? filter,
  }) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final recipes = snapshot.data!.docs
            .map((doc) => Recipe.fromFirestore(doc))
            .where((r) => filter == null ? true : filter(r))
            .toList();

        if (recipes.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                iconWidget,
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                Icon(Icons.chevron_left, color: Colors.grey.shade400),
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 100, // 🔒 fixed height for horizontal ListView
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: recipes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final recipe = recipes[index];
                  return RecipeMiniCard(recipe: recipe);
                },
              ),
            ),

            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  // ─────────────────────────────────────────────
  // Diet Classification (ROBUST + FUTURE-PROOF)
  // ─────────────────────────────────────────────
  bool _isVegetarian(Recipe recipe) {
    final diet = (recipe.diet ?? '').toLowerCase();
    return diet.contains('veg') && !diet.contains('non');
  }
}

// ─────────────────────────────────────────────
// Two-Tone Section Icon
// ─────────────────────────────────────────────
class TwoToneSectionIcon extends StatelessWidget {
  final IconData icon;
  final Color primary;
  final Color accent;

  const TwoToneSectionIcon({
    super.key,
    required this.icon,
    required this.primary,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 20, color: primary),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Recipe Mini Card (OVERFLOW-SAFE, DENSE)
// ─────────────────────────────────────────────
class RecipeMiniCard extends StatelessWidget {
  final Recipe recipe;

  const RecipeMiniCard({
    super.key,
    required this.recipe,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CookingModeScreen(recipe: recipe),
          ),
        );
      },
      child: Container(
        width: 118,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300.withOpacity(0.6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              recipe.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
            ),

            const Spacer(),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.shade100.withOpacity(0.8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                recipe.appliance.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.5,
                      color: Colors.grey.shade600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
