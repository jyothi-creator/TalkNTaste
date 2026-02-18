
import 'package:cloud_firestore/cloud_firestore.dart';

class Recipe {
  final String id;
  final String title;
  final String slug;
  final String description;

  final String cuisine;
  final String? region; // ✅ NEW (optional)
  final String diet;
  final String appliance;

  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int totalTimeMinutes;

  final int servings;
  final String difficulty;

  final List<String> ingredients;
  final List<String> ingredientTokens;
  final List<String> steps;
  final List<String> tips;

  final Map<String, dynamic>? nutrition;

  final String imageUrl;
  final List<String> tags;

  final bool isFeatured;
  final bool isPremium;

  final String status;
  final String? techniqueId;


  Recipe({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.cuisine,
    this.region, // ✅ NEW
    required this.diet,
    required this.appliance,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.totalTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.ingredientTokens,
    required this.steps,
    required this.tips,
    required this.imageUrl,
    required this.tags,
    required this.isFeatured,
    required this.isPremium,
    required this.status,
    this.nutrition,
    this.techniqueId,

  });

  factory Recipe.fromFirestore(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    return Recipe(
      id: doc.id,
      title: data['title'] ?? '',
      slug: data['slug'] ?? '',
      description: data['description'] ?? '',
      cuisine: data['cuisine'] ?? '',
      region: data['region'], // ✅ NEW (safe if null)
      diet: data['diet'] ?? '',
      appliance: data['appliance'] ?? '',
      prepTimeMinutes: data['prepTimeMinutes'] ?? 0,
      cookTimeMinutes: data['cookTimeMinutes'] ?? 0,
      totalTimeMinutes: data['totalTimeMinutes'] ?? 0,
      servings: data['servings'] ?? 1,
      difficulty: data['difficulty'] ?? 'easy',
      ingredients: List<String>.from(data['ingredients'] ?? []),
      ingredientTokens: List<String>.from(data['ingredientTokens'] ?? []),
      steps: List<String>.from(data['steps'] ?? []),
      tips: List<String>.from(data['tips'] ?? []),
      imageUrl: data['imageUrl'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      isFeatured: data['isFeatured'] ?? false,
      isPremium: data['isPremium'] ?? false,
      status: data['status'] ?? 'published',
      nutrition: data['nutrition'],
      techniqueId: data['techniqueId'] as String?,

    );
  }
}
