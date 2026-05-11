import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:foodsaver/database/database.dart';
import 'package:foodsaver/database/model_food.dart';
import 'package:foodsaver/common/categories.dart';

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
      ),
      Food(
        id: 2,
        name: "Marchew",
        description: "Dobra na oczy",
        img: 'https://az.przepisy.pl/www-przepisy-pl/www.przepisy.pl/przepisy3ii/img/variants/1280x0/marchewka253216.jpg',
        dateAdded: DateTime.now().subtract(const Duration(days: 10)),
        dateExpiration: DateTime.now().subtract(const Duration(days: 2)),
      )
    ];

    final missingFood = seedFood.where((e) => !existingIds.contains(e.id)).toList();

    if (missingFood.isNotEmpty) {
      await _db.insertFood(missingFood);
    }
  }

  Color getProgressColor(int daysLeft) {
    if (daysLeft >= 5) {
      double t = (daysLeft - 5) / 5.0;
      return Color.lerp(Colors.yellow, Colors.green, t.clamp(0.0, 1.0)) ?? Colors.green;

    } else if (daysLeft >= 3) {
      double t = (daysLeft - 3) / 2.0;
      return Color.lerp(Colors.orange, Colors.yellow, t.clamp(0.0, 1.0)) ?? Colors.yellow;

    } else if (daysLeft > 0) {
      double t = daysLeft / 3.0;
      return Color.lerp(Colors.red, Colors.orange, t.clamp(0.0, 1.0)) ?? Colors.red;

    } else {
      return Colors.red.shade900;
    }
  }

  String getCategoryImage(String category) {
    final foodName = category.toLowerCase().replaceAll(' ', '_');
    return "sa";
  }

  List<Category> get availableCategories => categories;

  @override
  void dispose() {
    _db.closeDB();
    super.dispose();
  }


}