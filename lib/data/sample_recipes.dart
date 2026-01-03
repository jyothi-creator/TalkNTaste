import '../models/recipe.dart';

final List<Recipe> sampleRecipes = [
  Recipe(
    id: 'butter_chicken',
    title: 'Butter Chicken',
    description: 'Creamy North Indian curry',
    ingredients: [
      'Chicken',
      'Butter',
      'Yogurt',
      'Tomato puree',
      'Garam masala',
      'Cream',
    ],
    steps: [
      'Marinate chicken with yogurt and spices.',
      'Heat butter in a pan and add tomato puree.',
      'Cook until oil separates.',
      'Add chicken and cook for 10 minutes.',
      'Add cream and simmer for 5 minutes.',
    ],
  ),
  Recipe(
    id: 'lemon_rice',
    title: 'Lemon Rice',
    description: 'South Indian tangy rice dish',
    ingredients: [
      'Cooked rice',
      'Lemon juice',
      'Mustard seeds',
      'Turmeric',
      'Green chilies',
    ],
    steps: [
      'Heat oil and add mustard seeds.',
      'Add chilies and turmeric.',
      'Add cooked rice and mix well.',
      'Turn off heat and add lemon juice.',
    ],
  ),
];
