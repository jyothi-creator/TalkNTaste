import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recipe.dart';

class RecipeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Recipe>> streamFamilyRecipes(String familyId) {
    return _db
        .collection('families')
        .doc(familyId)
        .collection('recipes')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList(),
        );
  }
}
