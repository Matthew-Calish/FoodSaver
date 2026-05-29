import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:foodsaver/db_model/recipe.dart';

import 'database.dart';
import 'food_item.dart';
import 'package:foodsaver/common/foodPresets.dart';

import 'food_item.dart';

class Repository {
  final DataBase _db;
  List<FoodItem> _cachedFoods = [];
  List<Recipe> _allRecipes = [];
  List<Recipe> _matchedRecipes = [];

  Repository(this._db);

  Future<List<FoodItem>> getFoods() async {
    if (_cachedFoods.isEmpty) {
      _cachedFoods = await _db.retrieveFood();
    }
    return _cachedFoods;
  }

  Future<void> addOrUpdateFood(FoodItem food) async {
    await _db.insertFood(food);
    _cachedFoods = await _db.retrieveFood();
  }

  Future<void> deleteFood(int id) async {
    await _db.deleteFood(id);
    _cachedFoods = await _db.retrieveFood();
  }

  Future<void> fetchAllRecipes() async {
    _allRecipes = await _getAllRecipesFirebase() ?? [];
  }

  List<Recipe> getAllRecipes() {
    return _allRecipes;
  }

  List<Recipe> getMatchedRecipes() {
    _matchedRecipes = _allRecipes.where((recipe) {
      return recipe.matchedIngredients.isNotEmpty;
    }).toList();
    return _matchedRecipes;
  }

  Future<List<Recipe>?> _getAllRecipesFirebase() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('recipes')
          .orderBy('title')
          // .limit(100)
          .get();

      List<Recipe> downloadedRecipes = [];

      for (var r in snapshot.docs) {

        final List<dynamic> ingredientsData = r.get('ingredients') ?? [];

        List<Ingredient> ingredients = ingredientsData
            .map((item) => Ingredient.fromMap(item as Map<String, dynamic>))
            .toList();

        List<Ingredient> matchedIngredients = ingredients.where((ingredient) {
          return _cachedFoods.any(
                (food) => food.name == ingredient.name.toLowerCase(),
          );
        }).toList();


        Recipe recipe = Recipe(
          recipeId: r.id,
          title: r.get('title'),
          ingredients: ingredients,
          matchedIngredients: matchedIngredients,
          url: r.get('url'),
          imageUrl: r.get('imageUrl'),
          desc: r.get('desc'),
          prepTime: r.get('prepTime'),
          kcal_100g: r.get('kcal_100g'),
          preparation: List<String>.from(r.get('preparation') ?? [],)
        );

        downloadedRecipes.add(recipe);
      }
      return downloadedRecipes;
    } catch (e) {
      print('Wystąpił błąd: $e');
    }
    return null;
  }
}
