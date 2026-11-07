import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:foodsaver/database/recipe.dart';
import 'package:foodsaver/common/notification_service.dart';
import 'database.dart';
import 'food_item.dart';
import 'package:foodsaver/common/foodPresets.dart';

class Repository extends ChangeNotifier {
  final DataBase _db;
  List<FoodItem> _cachedFoods = [];
  List<Recipe> _allRecipes = [];
  List<FoodPreset> _allFood = [];

  Repository(this._db) {
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    await getFoods();
    await _updateAllNotifications();
  }

  Future<List<FoodItem>> getFoods() async {
    if (_cachedFoods.isEmpty) {
      _cachedFoods = await _db.retrieveFood();
    }
    return _cachedFoods;
  }

  Future<void> addOrUpdateFood(FoodItem food) async {
    await _db.insertFood(food);
    _cachedFoods = await _db.retrieveFood();
    refreshMatching();
    await _updateAllNotifications();
    notifyListeners();
  }

  Future<void> deleteFood(int id) async {
    await _db.deleteFood(id);
    _cachedFoods = await _db.retrieveFood();
    refreshMatching();
    await _updateAllNotifications();
    notifyListeners();
  }

  Future<void> fetchAllRecipes() async {
    await getFoods();
    _allRecipes = await _getAllRecipesFirebase() ?? [];
    refreshMatching();
    notifyListeners();
  }

  List<Recipe> getAllRecipes() => _allRecipes;
  List<FoodPreset> getAllFood() {
    final Map<String, FoodPreset> uniquePresets = {};


    for (var downloaded in _allFood) {
      final key = downloaded.name.toLowerCase();
      if (!uniquePresets.containsKey(key)) {
        uniquePresets[key] = downloaded;
      }
    }

    return uniquePresets.values.toList();
  }

  List<Recipe> getMatchedRecipes() {
    return _allRecipes.where((recipe) => recipe.matchedIngredients.isNotEmpty).toList();
  }

  Future<int> getNotificationDays() async {
    String? val = await _db.getSetting('notification_days');
    return int.tryParse(val ?? '1') ?? 1;
  }

  Future<void> setNotificationDays(int days) async {
    await _db.saveSetting('notification_days', days.toString());
    await _updateAllNotifications();
    notifyListeners();
  }

  Future<TimeOfDay> getNotificationTime() async {
    String? val = await _db.getSetting('notification_time');
    if (val == null) return const TimeOfDay(hour: 10, minute: 0);
    final parts = val.split(':');
    if (parts.length != 2) return const TimeOfDay(hour: 10, minute: 0);
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 10,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  Future<void> setNotificationTime(TimeOfDay time) async {
    final timeStr = "${time.hour}:${time.minute}";
    await _db.saveSetting('notification_time', timeStr);
    await _updateAllNotifications();
    notifyListeners();
  }

  Future<void> _updateAllNotifications() async {
    final service = NotificationService();
    await service.cancelAllNotifications();
    
    final daysBefore = await getNotificationDays();
    final time = await getNotificationTime();
    final foods = await getFoods();
    
    for (var food in foods) {
      if (!food.isExpired) {
        await service.scheduleNotification(food, daysBefore, time);
      }
    }
  }

  void refreshMatching() {
    for (var recipe in _allRecipes) {
      recipe.matchedIngredients = [];
      for (var ingredient in recipe.ingredients) {

        ingredient.matchType = IngredientMatchType.none;

        bool isDirectMatch = _cachedFoods.any(
          (food) => food.name.toLowerCase() == ingredient.name.toLowerCase(),
        );

        if (isDirectMatch) {
          ingredient.matchType = IngredientMatchType.direct;
          recipe.matchedIngredients.add(ingredient);
          continue;
        }

        bool isAlternativeMatch = _cachedFoods.any(
          (food) => ingredient.alternatives.any(
            (alt) => food.name.toLowerCase() == alt.toLowerCase(),
          ),
        );

        if (isAlternativeMatch) {
          ingredient.matchType = IngredientMatchType.alternative;
          recipe.matchedIngredients.add(ingredient);
        }
      }
    }
  }

  Future<List<Recipe>?> _getAllRecipesFirebase() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('recipes2')
          .orderBy('title')
          .get();

      List<Recipe> downloadedRecipes = [];
      Set<String> downloadedFood = {};

      for (var r in snapshot.docs) {
        final List<dynamic> ingredientsData = r.get('ingredients') ?? [];
        List<Ingredient> ingredients = ingredientsData
            .map((item) => Ingredient.fromMap(item as Map<String, dynamic>))
            .toList();

        for (Ingredient ing in ingredients) {
          downloadedFood.add(ing.name);
          for (String alt in ing.alternatives) {
            downloadedFood.add(alt);
          }
        }

        downloadedRecipes.add(Recipe(
          recipeId: r.id,
          title: r.get('title'),
          ingredients: ingredients,
          matchedIngredients: [], // Zostanie wypełnione przez refreshMatching
          url: r.get('url'),
          imageUrl: r.get('imageUrl'),
          desc: r.get('desc'),
          prepTime: r.get('prepTime') ?? "",
          kcal_100g: r.get('kcal_100g').toString(),
          preparation: List<String>.from(r.get('preparation') ?? []),
        ));
      }
      _allFood = downloadedFood.map((s) {
        final matched = FoodPreset.match(s);
        return FoodPreset(name: s, fileName: matched?.fileName);
      }).toList();
      return downloadedRecipes;
    } catch (e) {
      debugPrint('Błąd pobierania: $e');
    }
    return null;
  }
}
