import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';
import 'recipe_preview_screen.dart';

class RecipeLibraryScreen extends StatefulWidget {
  final String? applianceFilter;

  const RecipeLibraryScreen({
    super.key,
    this.applianceFilter,
  });

  @override
  State<RecipeLibraryScreen> createState() => _RecipeLibraryScreenState();
}

class _RecipeLibraryScreenState extends State<RecipeLibraryScreen> {
  bool get _isApplianceMode => widget.applianceFilter != null;

  String _searchQuery = '';

  String _canon(String v) => v.toLowerCase().replaceAll(' ', '_').trim();

  @override
  Widget build(BuildContext context) {
    Query<Map<String, dynamic>> baseQuery =
        FirebaseFirestore.instance.collection('recipes');

    // Only show published recipes
    baseQuery = baseQuery.where('status', isEqualTo: 'published');

    // Appliance filter if provided
    if (_isApplianceMode) {
      baseQuery = baseQuery.where(
        'appliance',
        isEqualTo: _canon(widget.applianceFilter!),
      );
    }

    baseQuery = baseQuery.orderBy('updatedAt', descending: true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        leading: const BackButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isApplianceMode
            ? SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.applianceFilter!
                          .replaceAll('_', ' ')
                          .toUpperCase(),
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    _buildSearchBar(),
                    const SizedBox(height: 20),

                    _buildSection(
                      title: 'Vegetarian Picks',
                      iconWidget: const TwoToneSectionIcon(
                        icon: Icons.eco,
                        primary: Color(0xFF2E7D32),
                        accent: Color(0xFFA5D6A7),
                      ),
                      stream: baseQuery.snapshots(),
                      filter: (r) => _isVegetarian(r),
                    ),

                    _buildSection(
                      title: 'Meat Picks',
                      iconWidget: const TwoToneSectionIcon(
                        icon: Icons.restaurant,
                        primary: Color(0xFF6D4C41),
                        accent: Color(0xFFD7CCC8),
                      ),
                      stream: baseQuery.snapshots(),
                      filter: (r) => !_isVegetarian(r),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(),
                    const SizedBox(height: 20),

                    _buildSection(
                      title: 'Quick Picks',
                      iconWidget: const TwoToneSectionIcon(
                        icon: Icons.star,
                        primary: Color(0xFFF5B700),
                        accent: Color(0xFF6B7280),
                      ),
                      stream: baseQuery.limit(10).snapshots(),
                    ),

                    _buildSection(
                      title: 'Vegetarian Picks',
                      iconWidget: const TwoToneSectionIcon(
                        icon: Icons.eco,
                        primary: Color(0xFF2E7D32),
                        accent: Color(0xFFA5D6A7),
                      ),
                      stream: baseQuery.snapshots(),
                      filter: _isVegetarian,
                    ),

                    _buildSection(
                      title: 'Meat Picks',
                      iconWidget: const TwoToneSectionIcon(
                        icon: Icons.restaurant,
                        primary: Color(0xFF6D4C41),
                        accent: Color(0xFFD7CCC8),
                      ),
                      stream: baseQuery.snapshots(),
                      filter: (r) => !_isVegetarian(r),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SEARCH
  // ─────────────────────────────────────────────

  Widget _buildSearchBar() {
    return TextField(
      key: const ValueKey('recipe_search'),
      onChanged: (value) {
        setState(() {
          _searchQuery = value.trim().toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'Search recipes',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        isDense: true,
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SECTIONS
  // ─────────────────────────────────────────────

  Widget _buildSection({
    required String title,
    required Widget iconWidget,
    required Stream<QuerySnapshot<Map<String, dynamic>>> stream,
    bool Function(Recipe recipe)? filter,
  }) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final recipes = snapshot.data!.docs
            .map((doc) => Recipe.fromFirestore(doc))
            .where((r) => filter == null ? true : filter(r))
            .where((r) {
              if (_searchQuery.isEmpty) return true;
              return r.title.toLowerCase().contains(_searchQuery);
            })
            .toList();

        if (recipes.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                iconWidget,
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recipes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return RecipeMiniCard(recipe: recipes[index]);
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  bool _isVegetarian(Recipe recipe) {
    final diet = recipe.diet.toLowerCase();
    return diet.contains('veg') && !diet.contains('non');
  }
}

// ─────────────────────────────────────────────
// UI COMPONENTS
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
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
        ),
      ],
    );
  }
}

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
            builder: (_) => RecipePreviewScreen(recipe: recipe),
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
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              recipe.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              recipe.appliance.toUpperCase(),
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
