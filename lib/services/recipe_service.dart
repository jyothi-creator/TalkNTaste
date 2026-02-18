import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recipe.dart';

class RecipeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _recipesRef =>
      _db.collection('recipes');

  /// Public app stream (published only)
  Stream<List<Recipe>> streamPublishedRecipes() {
    return _recipesRef
        .where('status', isEqualTo: 'published')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList(),
        );
  }

  /// Admin/dev stream (all recipes)
  Stream<List<Recipe>> streamAllRecipes() {
    return _recipesRef
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList(),
        );
  }
}
