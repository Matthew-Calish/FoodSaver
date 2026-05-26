import 'package:cloud_firestore/cloud_firestore.dart';

import '../db_model/recipe.dart';

//Uwaga deprecated - na ten moment

Future<List<Recipe>?> getAllRecipesFirebase() async {
  try {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('recipes')
        .orderBy('title')
        // .limit(100)
        .get();

    List<Recipe> downloadedRecipes = [];

    for (var r in snapshot.docs) {
      Recipe recipe = Recipe(
        recipeId: r.id,
        title: r.get('title'),
        ingredients: List<String>.from(r.get('ingredients') ?? []),
        matchedIngredients: [],
        url: r.get('url'),
        imageUrl: r.get('imageUrl'),
        desc: r.get('desc'),
        prepTime: r.get('prepTime'),
        kcal_100g: r.get('kcal_100g'),
        preparation: r.get('preparation'),
      );

      downloadedRecipes.add(recipe);
    }
    return downloadedRecipes;
  } catch (e) {
    print('Wystąpił błąd: $e');
  }
  return null;
}
