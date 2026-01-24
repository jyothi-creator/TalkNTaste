class RecipeFilters {
  String? diet;        // Veg, Non-Veg, Vegan, Jain
  String? mealType;    // Breakfast, Lunch, Dinner, Snack
  String? time;        // <15, 15-30, 30-60
  String? difficulty; // Easy, Medium, Advanced

  bool get isEmpty =>
      diet == null &&
      mealType == null &&
      time == null &&
      difficulty == null;

  void clear() {
    diet = null;
    mealType = null;
    time = null;
    difficulty = null;
  }
}
