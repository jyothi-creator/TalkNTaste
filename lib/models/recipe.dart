import 'package:cloud_firestore/cloud_firestore.dart';

class Recipe {
  final String id;
  final String title;
  final List<String> ingredients;
  final List<String> steps;

  /// stovetop | instant_pot | air_fryer | oven | no_cook | ...
  final String appliance;

  /// vegetarian | non_veg
  final String diet;

  /// e.g. ['indian']
  final List<String> category;

  /// Optional reference to a Flavor Boost / Technique
  /// Stored as document ID under:
  /// families/{familyId}/techniques/{techniqueId}
  final String? techniqueId;

  Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.appliance,
    required this.diet,
    required this.category,
    this.techniqueId,
  });

  // ==========================
  // Firestore → Recipe
  // ==========================
  factory Recipe.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();

    List<String> normalizeList(dynamic value) {
      if (value == null) return [];

      if (value is List) {
        return value
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }

      if (value is String) {
        return value
            .split(RegExp(r'\n|,'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }

      return [];
    }

    String normalizeDiet(dynamic value) {
      if (value == null) return 'vegetarian';

      final v = value.toString().toLowerCase().trim();

      if (v == 'non-veg' || v == 'non_veg') return 'non_veg';
      return 'vegetarian';
    }

    String normalizeAppliance(dynamic value) {
      if (value == null) return 'NA';
      final v = value.toString().trim();
      if (v.isEmpty) return 'NA';
      return v; // keep DB truth; UI formats display
    }

    return Recipe(
      id: doc.id,
      title: data['title'] ?? 'Untitled Recipe',
      ingredients: normalizeList(data['ingredients']),
      steps: normalizeList(data['steps']),
      appliance: normalizeAppliance(data['appliance']), // ✅ no stovetop fallback
      diet: normalizeDiet(data['diet']),
      category: (data['category'] is List)
          ? List<String>.from(data['category'])
          : [],
      techniqueId: data['techniqueId'], // ✅ correct reference field
    );
  }
}
