import 'package:flutter/material.dart';
import 'package:foodsaver/recipes/selected_recipe_screen.dart';
import '../common/navigation.dart';
import 'filter_options.dart';
import 'scraping/recipe.dart';

class RecipesViewModel extends ChangeNotifier {

  RecipesViewModel();

  final List<Recipe> _recipes = [
    Recipe(
      id: 0,
      name: "Zupa Pomidorowa",
      shortDesc: "Bardzo dobra zupa",
      ingredients: ["pomidor", "ziemniaki", "marchew"],
      imagePath: 'https://az.przepisy.pl/www-przepisy-pl/www.przepisy.pl/przepisy3ii/img/variants/800x0/zupa_pomidorowa9016481584951161000.jpg',
      prepTime: '50 min',
    ),
    Recipe(
      id: 1,
      name: "Kotlety mielone",
      shortDesc: "Tak zwane sznycle",
      imagePath: "https://www.kwestiasmaku.com/sites/v123.kwestiasmaku.com/files/mielone_02.jpg",
      ingredients: ["mięso mielone", "ziemniaki", "ogórek", "śmietana"],
      prepTime: '2 godz. 15 min',
    ),
    Recipe(
      id: 1,
      name: "Massaman Curry",
      shortDesc: "Bardzo dobre tajskie danie",
      ingredients: ["ziemniaki", "papryka", "kurczak", "ryż", "cebula", "czosnek", "limonka", "pasta curry"],
      imagePath: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRv7zhANorXAPu1OqaSPkmTJDzb6KI-No1w3g&s',
      prepTime: '3 godz.',
    )
  ];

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

  void goToSelectedRecipeScreen(BuildContext context){
    animatedNavigation(context, const SelectedRecipeScreen(), _selectedRecipeScreenDispose);
  }

  void _selectedRecipeScreenDispose(){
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


}