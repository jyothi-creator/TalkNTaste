import 'package:cloud_firestore/cloud_firestore.dart';

class Recipe {
  final String id;
  final String title;
  final List<String> ingredients;
  final List<String> steps;

  Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.steps,
  });

  factory Recipe.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    List<String> _normalize(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value.map((e) => e.toString()).toList();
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

    return Recipe(
      id: doc.id,
      title: data['title'] ?? 'Untitled Recipe',
      ingredients: _normalize(data['ingredients']),
      steps: _normalize(data['steps']),
    );
  }
}
