import 'package:flutter/material.dart';

class IngredientsScreen extends StatelessWidget {
  final dynamic ingredients; // <-- IMPORTANT: dynamic on purpose
  final VoidCallback onStartCooking;

  const IngredientsScreen({
    super.key,
    required this.ingredients,
    required this.onStartCooking,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, List<String>> normalized =
        _normalizeIngredients(ingredients);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ingredients"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: normalized.entries
                    .where((e) => e.value.isNotEmpty)
                    .map<Widget>(
                      (entry) => IngredientSection(
                        title: entry.key,
                        items: entry.value,
                      ),
                    )
                    .toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onStartCooking,
                  child: const Text(
                    "Cook Step-by-Step",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Accepts List<String> OR Map<String, List>
  Map<String, List<String>> _normalizeIngredients(dynamic raw) {
    // Case 1: OLD recipes → flat list
    if (raw is List) {
      return {
        "Ingredients": raw.map((e) => e.toString()).toList(),
      };
    }

    // Case 2: NEW recipes → categorized map
    if (raw is Map) {
      return raw.map<String, List<String>>(
        (key, value) => MapEntry(
          _prettyCategory(key.toString()),
          (value as List).map((e) => e.toString()).toList(),
        ),
      );
    }

    // Fallback (should never happen)
    return {};
  }

  String _prettyCategory(String raw) {
    switch (raw.toLowerCase()) {
      case 'aromatics':
        return 'Tempering';
      case 'fats':
        return 'Fats & Oils';
      case 'acid':
        return 'Liquids & Acids';
      case 'other':
        return 'Garnish / Other';
      default:
        return raw;
    }
  }
}

class IngredientSection extends StatelessWidget {
  final String title;
  final List<String> items;

  const IngredientSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("•  "),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
