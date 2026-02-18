import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recipe.dart';
import 'recipe_preview_screen.dart';

class SmartCookScreen extends StatefulWidget {
  const SmartCookScreen({super.key});

  @override
  State<SmartCookScreen> createState() => _SmartCookScreenState();
}

class _SmartCookScreenState extends State<SmartCookScreen> {
  final TextEditingController _ingredientController =
      TextEditingController();

  final List<String> _selectedIngredients = [];
  String? _selectedAppliance;

  final List<String> appliances = [
    'air_fryer',
    'instant_pot',
    'stove_top',
    'oven',
  ];

  ////////////////////////////////////////////////////////////
  /// INGREDIENT MANAGEMENT
  ////////////////////////////////////////////////////////////

  void _addIngredient(String value) {
    final trimmed =
        value.trim().toLowerCase().replaceAll(' ', '_');

    if (trimmed.isEmpty) return;

    if (!_selectedIngredients.contains(trimmed)) {
      setState(() {
        _selectedIngredients.add(trimmed);
      });
    }

    _ingredientController.clear();
  }

  void _removeIngredient(String ingredient) {
    setState(() {
      _selectedIngredients.remove(ingredient);
    });
  }

  ////////////////////////////////////////////////////////////
  /// QUERY BUILDER
  ////////////////////////////////////////////////////////////

  Query<Map<String, dynamic>> _buildQuery() {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance
            .collection('recipes')
            .where('status', isEqualTo: 'published');

    if (_selectedAppliance != null) {
      query = query.where(
        'appliance',
        isEqualTo: _selectedAppliance,
      );
    }

    if (_selectedIngredients.isNotEmpty) {
      // Firestore max 10 values
      final limited =
          _selectedIngredients.take(10).toList();

      query = query.where(
        'ingredientTokens',
        arrayContainsAny: limited,
      );
    }

    return query;
  }

  ////////////////////////////////////////////////////////////
  /// UI
  ////////////////////////////////////////////////////////////

 @override
Widget build(BuildContext context) {
  final bottomInset = MediaQuery.of(context).viewInsets.bottom;
  final hasFilters =
      _selectedIngredients.isNotEmpty || _selectedAppliance != null;

  return Scaffold(
    appBar: AppBar(
      title: const Text(
        "Smart Cook",
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      backgroundColor: const Color(0xFF5E35B1), // Subtle Luxury Purple
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            ////////////////////////////////////////////////////////////
            /// HEADER
            ////////////////////////////////////////////////////////////

            const Text(
              "Cook with what you have",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D2D2D), // Soft dark gray for the title
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "We’ll instantly find recipes based on your ingredients.",
              style: TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 20),

            ////////////////////////////////////////////////////////////
            /// FEATURED (ONLY WHEN NO FILTERS)
            ////////////////////////////////////////////////////////////

            if (!hasFilters) ...[
              const Text(
                "Featured Today",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 120, // Slightly smaller featured cards
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>( 
                  stream: FirebaseFirestore.instance
                      .collection('recipes')
                      .where('status', isEqualTo: 'published')
                      .limit(5)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final featured = snapshot.data!.docs
                        .map((doc) => Recipe.fromFirestore(doc))
                        .toList();

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      itemBuilder: (context, index) {
                        final recipe = featured[index];

                        return Container(
                          width: 180,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.grey.shade100,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RecipePreviewScreen(recipe: recipe),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recipe.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    recipe.appliance
                                        .replaceAll('_', ' '),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),
            ],

            ////////////////////////////////////////////////////////////
            /// INGREDIENT SEARCH
            ////////////////////////////////////////////////////////////

            TextField(
              controller: _ingredientController,
              textInputAction: TextInputAction.done,
              onSubmitted: _addIngredient,
              decoration: InputDecoration(
                hintText: "Add ingredients (e.g. tomato)",
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 12),

            if (_selectedIngredients.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedIngredients.map((ingredient) {
                  return Chip(
                    label: Text(
                      ingredient.replaceAll('_', ' '),
                    ),
                    onDeleted: () => _removeIngredient(ingredient),
                  );
                }).toList(),
              ),

            const SizedBox(height: 24),

            ////////////////////////////////////////////////////////////
            /// APPLIANCE FILTER
            ////////////////////////////////////////////////////////////

            const Text(
              "Choose Your Appliance",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: appliances.map((appliance) {
                final isSelected = _selectedAppliance == appliance;

                return ChoiceChip(
                  label: Text(
                    appliance.replaceAll('_', ' ').toUpperCase(),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFF5E35B1), // Soft Purple
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedAppliance =
                          isSelected ? null : appliance;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            ////////////////////////////////////////////////////////////
            /// RESULTS
            ////////////////////////////////////////////////////////////

            if (hasFilters) ...[
              const Text(
                "Smart Matches",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
            ],

            if (!hasFilters)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    "Start by adding ingredients to see smart matches.",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              )
            else
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>( // Query
                stream: _buildQuery().snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Text(
                        "No matching recipes found.\nTry adjusting your ingredients.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    );
                  }

                  final recipes = snapshot.data!.docs
                      .map((doc) => Recipe.fromFirestore(doc))
                      .toList();

                  return Column(
                    children: recipes.map((recipe) {
                      return Card(
                        margin:
                            const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          title: Text(recipe.title),
                          subtitle: Text(
                            recipe.appliance
                                .replaceAll('_', ' '),
                          ),
                          trailing: const Icon(
                              Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecipePreviewScreen(
                                  recipe: recipe,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
          ],
        ),
      ),
    ),
  );
}
}