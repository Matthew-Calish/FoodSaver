import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:foodsaver/recipes/selected_recipe_screen.dart';
import '../common/navigation.dart';
import 'package:http/http.dart' as http;
import '../food/food_viewmodel.dart';
import 'package:foodsaver/recipes/filter_options.dart';
import 'scraping/recipe.dart';

class RecipesViewModel extends ChangeNotifier {

  RecipesViewModel() {
    fetchRecipesFirebase();
  }


  FoodViewModel? _foodViewModel;
  List<String>? _lastIngredients;

  List<Recipe> _recipes = [];

  List<Recipe> _filteredRecipes = [];

  List<Recipe> get recipes => _recipes;
  List<Recipe> get filteredRecipes => _filteredRecipes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Recipe? _selectedRecipe;
  Recipe? get selectedRecipe => _selectedRecipe;

  void selectRecipe(Recipe recipe) {
    _selectedRecipe = recipe;
    notifyListeners();
  }

  void goToSelectedRecipeScreen(BuildContext context) {
    animatedNavigation(
      context,
      const SelectedRecipeScreen(),
      _selectedRecipeScreenDispose,
    );
  }

  void _selectedRecipeScreenDispose() {
    _selectedRecipe = null;
  }

  FilterOption _selectedFilterOption = FilterOption.dopasowane;
  FilterOption get selectedFilterOption => _selectedFilterOption;

  set selectedFilterOption(FilterOption value) {
    _selectedFilterOption = value;
    notifyListeners();
  }

  final _recipeSearchController = TextEditingController();
  TextEditingController get recipeSearchController => _recipeSearchController;
  //
  // void updateFoodViewModel(FoodViewModel newFoodVm) {
  //   if (_foodViewModel != newFoodVm) {
  //     _foodViewModel?.removeListener(_onFoodChanged);
  //
  //     _foodViewModel = newFoodVm;
  //
  //     _foodViewModel!.addListener(_onFoodChanged);
  //
  //     // Odpalamy pierwsze odpytanie w mikrotasku, aby absolutnie
  //     // uniknąć błędu "setState() during build" przy starcie aplikacji!
  //     Future.microtask(() => _onFoodChanged());
  //   }
  // }
  //
  // @override
  // void dispose() {
  //   _foodViewModel?.removeListener(_onFoodChanged);
  //   super.dispose();
  // }
  //
  // void _onFoodChanged() {
  //   if (_foodViewModel == null) return;
  //
  //   final currentIngredients = _foodViewModel!.foods
  //       .map((e) => e.name)
  //       .toList();
  //   final sortedCurrent = List<String>.from(currentIngredients)..sort();
  //
  //   // Naprawiona logika sprawdzania zmian (bez bugów przy ładowaniu)
  //   if (_lastIngredients != null) {
  //     final sortedLast = List<String>.from(_lastIngredients!)..sort();
  //     if (listEquals(sortedLast, sortedCurrent)) {
  //       return; // Zawartość lodówki taka sama, nie uderzamy do API
  //     }
  //   }
  //
  //   _lastIngredients = List.from(currentIngredients);
  //   _fetchMatchedRecipes(currentIngredients);
  // }
  //
  // Future<void> _fetchMatchedRecipes(List<String> ingredients) async {
  //   if (ingredients.isEmpty) {
  //     _recipes = [];
  //     _errorMessage = "Brak produktów. Dodaj jedzenie, aby zobaczyć przepisy!";
  //     notifyListeners();
  //     return;
  //   }
  //
  //   _isLoading = true;
  //   _errorMessage = null;
  //   notifyListeners();
  //
  //   try {
  //     final url = Uri.parse('http://10.0.2.2:8000/api/recipes/search');
  //
  //     final response = await http.post(
  //       url,
  //       headers: {
  //         'accept': 'application/json',
  //         'Content-Type':
  //             'application/json; charset=utf-8', // Dodano charset dla polskiego języka w body
  //       },
  //       body: jsonEncode({"ingredients": ingredients}),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final decodedBody = utf8.decode(response.bodyBytes);
  //       final Map<String, dynamic> data = json.decode(decodedBody);
  //
  //       // Zabezpieczenie przed pustą listą lub brakiem klucza w JSON
  //       final List<dynamic> recipesJson = data['recipes'] ?? [];
  //
  //       _recipes = recipesJson
  //           .map((jsonItem) => Recipe.fromJson(jsonItem))
  //           .toList();
  //
  //       if (_recipes.isEmpty) {
  //         _errorMessage = "Nie znaleźliśmy przepisów dla Twoich produktów.";
  //       }
  //     } else {
  //       _errorMessage = 'Błąd serwera. Kod statusu: ${response.statusCode}';
  //     }
  //   } catch (e) {
  //     _errorMessage = 'Błąd połączenia: $e';
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }

  Future<void> fetchRecipesFirebase() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('recipes')
          .get();

      for (var doc in snapshot.docs) {

        Recipe recipe = Recipe(
          recipeId: doc.id,
          title: doc.get('title'),
          matchedCount: 5,
          totalCount: 10,
          missingCount: 5,
          ingredients: List<String>.from(doc.get('ingredients') ?? []),
          matchedIngredientsFlat: [
            'makaron'
          ],
          sourceUrl: doc.get('url'),
          imageUrl: doc.get('image_url'),
          description: doc.get('desc'),
          prepTime: doc.get('prep_time'),
          kcal100g: doc.get('kcal_100g'),
          preparation: doc.get('preparation'),
        );

        _recipes.add(recipe);
      }

      notifyListeners();
    } catch (e) {
      print('Wystąpił błąd: $e');
    }
  }
}
