import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:foodsaver/database/database.dart';
import 'package:foodsaver/database/model_food.dart';

class FoodViewModel extends ChangeNotifier {

  FoodViewModel() {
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

    final seedFood = <Food>[
      Food(
        id: 0,
        name: "Pomidor",
        description: "Malinowy",
        img: 'https://cebule-kwiatowe.pl/files/fotom-5981/pomidor-malinowy-ber-1.jpg?ts=1674833046',
        dateAdded: DateTime.now().subtract(const Duration(days: 1)),
        dateExpiration: DateTime.now().add(const Duration(days: 10)),
      ),
      Food(
        id: 1,
        name: "Kiełki słonecznika jajajajajajajjajaaj",
        description: "Trzeba zjesc co sie bedzie marnowac",
        img: 'https://wegepedia.pl/wp-content/uploads/2025/03/kielki-slonecznika-jak-hodowac-uprawiac.jpg',
        dateAdded: DateTime.now().subtract(const Duration(days: 10)),
        dateExpiration: DateTime.now().add(const Duration(days: 2)),
      )
    ];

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