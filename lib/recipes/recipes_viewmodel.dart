import 'package:flutter/material.dart';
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
  bool _isLoading = false;
  String? _errorMessage;


  List<Recipe> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;


  FilterOption _selectedFilterOption = FilterOption.dopasowane;
  FilterOption get selectedFilterOption => _selectedFilterOption;
  set selectedFilterOption(FilterOption value) {
    _selectedFilterOption = value;
    notifyListeners();
  }

  final _recipeSearchController = TextEditingController();
  TextEditingController get recipeSearchController => _recipeSearchController;


}