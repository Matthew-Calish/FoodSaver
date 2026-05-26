import 'database.dart';
import 'food_item.dart';
import 'package:foodsaver/common/foodPresets.dart';

import 'food_item.dart';

class Repository {

  final DataBase _db;
  List<FoodItem> _cachedFoods = [];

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

}