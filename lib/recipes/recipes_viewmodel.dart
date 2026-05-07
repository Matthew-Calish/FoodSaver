import 'package:flutter/material.dart';

class RecipesViewModel extends ChangeNotifier {

  RecipesViewModel();

  final List<String> _recipes = [];

  List<String> get recipes => _recipes;

}