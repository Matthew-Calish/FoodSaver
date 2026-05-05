import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:foodsaver/database/database.dart';
import 'package:foodsaver/database/model_food.dart';

class FoodScreenViewModel extends ChangeNotifier {

  FoodScreenViewModel() {
    _initAndLoadFoods();
  }

  final DataBase _db = DataBase();

  List<Food> _foods = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Food> get foods => _foods;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;


  Future<void> _initAndLoadFoods() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _db.initializeDB();
      await _seedFoodIfNeeded();
      _foods = await _db.retrieveFood();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteFood(int id) async {
    await _db.deleteFood(id);
    _foods = await _db.retrieveFood();
    notifyListeners();
  }

  Future<void> _seedFoodIfNeeded() async {
    final existingFood = await _db.retrieveFood();
    final existingIds = existingFood.map((e) => e.id).toList();

    final seedFood = <Food>[];

    final missingFood = seedFood.where((e) => !existingIds.contains(e.id)).toList();

    if (missingFood.isNotEmpty) {
      await _db.insertFood(missingFood);
    }
  }

  @override
  void dispose() {
    _db.closeDB();
    super.dispose();
  }


}