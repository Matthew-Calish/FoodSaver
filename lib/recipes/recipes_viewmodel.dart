import 'dart:convert';
import 'dart:developer' as Logger;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:foodsaver/recipes/selected_recipe_screen.dart';
import '../common/navigation.dart';
import 'package:http/http.dart' as http;
import '../db_model/repository.dart';
import 'package:foodsaver/recipes/filter_options.dart';
import '../db_model/recipe.dart';

class RecipesViewModel extends ChangeNotifier {

  final Repository _repository;

  RecipesViewModel(this._repository) {
    _fetchRecipes();
  }

  List<Recipe> _displayedRecipes = [];
  List<Recipe> get recipes => _displayedRecipes;


  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Recipe? _selectedRecipe;
  Recipe? get selectedRecipe => _selectedRecipe;

  Future<void> _fetchRecipes() async {
    _isLoading = true;
    notifyListeners();

    try{
      _displayedRecipes = await _repository.fetchAllRecipes();
      Logger.log("Start loading recipes");
    }catch(e){
      _errorMessage = e.toString();
    }
    finally{
      _isLoading = false;
      Logger.log("Koniec");
      Logger.log(_displayedRecipes.length.toString());
      notifyListeners();
    }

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

  FilterOption _selectedFilterOption = FilterOption.wszystko;
  FilterOption get selectedFilterOption => _selectedFilterOption;

  void filterRecipes(FilterOption value){
    if(value == FilterOption.dopasowane){
      _selectedFilterOption = FilterOption.dopasowane;
      _displayedRecipes = _repository.getMatchedRecipes();
    }else{
      _selectedFilterOption = FilterOption.wszystko;
      _displayedRecipes = _repository.getAllRecipes();
    }
    notifyListeners();
  }

  final _recipeSearchController = TextEditingController();
  TextEditingController get recipeSearchController => _recipeSearchController;

}
