import 'dart:developer' as Logger;
import 'package:flutter/material.dart';
import 'package:foodsaver/recipes/selected_recipe_screen.dart';
import '../common/navigation.dart';
import '../db_model/repository.dart';
import 'package:foodsaver/recipes/filter_options.dart';
import '../db_model/recipe.dart';

class RecipesViewModel extends ChangeNotifier {
  final Repository _repository;

  RecipesViewModel(this._repository) {
    _repository.addListener(notifyListeners);
    _recipeSearchController.addListener(notifyListeners);
    _fetchRecipes();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Recipe? _selectedRecipe;
  Recipe? get selectedRecipe => _selectedRecipe;

  FilterOption _selectedFilterOption = FilterOption.dopasowane;
  FilterOption get selectedFilterOption => _selectedFilterOption;

  final _recipeSearchController = TextEditingController();
  TextEditingController get recipeSearchController => _recipeSearchController;

  List<Recipe> get recipes {
    List<Recipe> baseList = _selectedFilterOption == FilterOption.dopasowane
        ? _repository.getMatchedRecipes()
        : _repository.getAllRecipes();

    if (_recipeSearchController.text.isNotEmpty) {
      return baseList.where((r) => 
        r.title.toLowerCase().contains(_recipeSearchController.text.toLowerCase())
      ).toList();
    }
    
    return baseList;
  }

  Future<void> _fetchRecipes() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.fetchAllRecipes();
      Logger.log("Recipes loaded and matched");
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterRecipes(FilterOption value) {
    _selectedFilterOption = value;
    notifyListeners();
  }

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

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    _recipeSearchController.removeListener(notifyListeners);
    _recipeSearchController.dispose();
    super.dispose();
  }
}
