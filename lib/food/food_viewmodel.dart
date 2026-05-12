import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:foodsaver/database/database.dart';
import 'package:foodsaver/database/food_item.dart';
import 'package:foodsaver/common/categories.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'add&edit_food_screen.dart';

class FoodViewModel extends ChangeNotifier {
  FoodViewModel() {
    _initAndLoadFoods();
  }

  final DataBase _db = DataBase();

  List<FoodItem> _foods = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<FoodItem> get foods => _foods;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  FoodItem? _currentFood;
  FoodItem? get currentFood => _currentFood;
  set currentFood(FoodItem item) {
    _currentFood = item;
    _currentImageFile = item.imagePath != null ? File(item.imagePath!) : null;

    if(availableCategories.any((c) => c.name == item.category)){
      _currentCategoryAssetPath = availableCategories.firstWhere((c) => c.name == item.category).assetPath;
    }

    notifyListeners();
  }

  File? _currentImageFile;
  String? _currentCategoryAssetPath;


  File? get currentImageFile => _currentImageFile;
  String? get currentCategoryAssetPath => _currentCategoryAssetPath;



  List<Category> get availableCategories => categories;

  Future<void> _initAndLoadFoods() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _db.initializeDB();
      // await _seedFoodIfNeeded();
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

  Future<void> addOrUpdateFood({
    int? id,
    required String name,
    String? description,
    required String category,
    required DateTime dateAdded,
    required DateTime expirationDate,
  }) async {

    String? localImagePath;

    if (_currentImageFile != null){
      localImagePath = await saveImageLocally(_currentImageFile!);
    }

    FoodItem newFood = FoodItem(
      id: id,
      name: name,
      description: description,
      category: category,
      imagePath: localImagePath,
      dateAdded: dateAdded,
      expirationDate: expirationDate,
    );

    await _db.insertFood(newFood);
    _foods = await _db.retrieveFood();

    notifyListeners();
  }

  Future<void> _seedFoodIfNeeded() async {
    final existingFood = await _db.retrieveFood();
    final existingIds = existingFood.map((e) => e.id).toList();

    final seedFood = <FoodItem>[
      FoodItem(
        id: 0,
        name: "Pomidor",
        description: "Malinowy",
        category: "pomidor",
        imagePath:
            'https://cebule-kwiatowe.pl/files/fotom-5981/pomidor-malinowy-ber-1.jpg?ts=1674833046',
        dateAdded: DateTime.now().subtract(const Duration(days: 1)),
        expirationDate: DateTime.now().add(const Duration(days: 10)),
      ),
      FoodItem(
        id: 1,
        name: "Kiełki słonecznika jajajajajajajjajaaj",
        category: "chleb",
        description: "Trzeba zjesc co sie bedzie marnowac",
        imagePath:
            'https://wegepedia.pl/wp-content/uploads/2025/03/kielki-slonecznika-jak-hodowac-uprawiac.jpg',
        dateAdded: DateTime.now().subtract(const Duration(days: 10)),
        expirationDate: DateTime.now().add(const Duration(days: 2)),
      ),
      FoodItem(
        id: 2,
        name: "Marchew",
        category: "marchew",
        description: "Dobra na oczy",
        imagePath:
            'https://az.przepisy.pl/www-przepisy-pl/www.przepisy.pl/przepisy3ii/img/variants/1280x0/marchewka253216.jpg',
        dateAdded: DateTime.now().subtract(const Duration(days: 10)),
        expirationDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    final missingFood = seedFood
        .where((e) => !existingIds.contains(e.id))
        .toList();

    if (missingFood.isNotEmpty) {
      for (final food in missingFood) {
        await _db.insertFood(food);
      }
    }
  }

  Future<void> takePicture() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      _currentImageFile = File(pickedFile.path);
      notifyListeners();
    }
  }

  Future<String> saveImageLocally(File cameraImage) async {
    final directory = await getApplicationDocumentsDirectory();

    final fileName = 'food_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final savedImagePath = '${directory.path}/$fileName';

    await cameraImage.copy(savedImagePath);

    return savedImagePath;
  }

  void checkAndSetCategory(String value) {

    final matches = availableCategories.where((c) => c.name.toLowerCase() == value.trim().toLowerCase());

    final foundCategory = matches.isNotEmpty ? matches.first : null;

    _currentCategoryAssetPath = foundCategory?.assetPath;
    notifyListeners();

  }

  Color getProgressColor(int daysLeft) {
    if (daysLeft >= 5) {
      double t = (daysLeft - 5) / 5.0;
      return Color.lerp(Colors.yellow, Colors.green, t.clamp(0.0, 1.0)) ??
          Colors.green;
    } else if (daysLeft >= 3) {
      double t = (daysLeft - 3) / 2.0;
      return Color.lerp(Colors.orange, Colors.yellow, t.clamp(0.0, 1.0)) ??
          Colors.yellow;
    } else if (daysLeft > 0) {
      double t = daysLeft / 3.0;
      return Color.lerp(Colors.red, Colors.orange, t.clamp(0.0, 1.0)) ??
          Colors.red;
    } else {
      return Colors.red.shade900;
    }
  }

  void goToAddEditFoodScreen(BuildContext context){
    Navigator.push(
        context,
        PageRouteBuilder(

          pageBuilder: (context, animation, secondaryAnimation) {
            return const AddEditFoodScreen();
          },

          transitionDuration: const Duration(milliseconds: 300),

          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;

            var curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );

            var slideTween = Tween(begin: begin, end: end);

            return FadeTransition(
              opacity: curvedAnimation,
              child: SlideTransition(
                position: slideTween.animate(curvedAnimation),
                child: child,
              ),
            );
          },
        )
    ).then((_) {
      _addEditScreenDispose();
    });
  }

  void _addEditScreenDispose(){
    _currentFood = null;
    _currentImageFile = null;
    _currentCategoryAssetPath = null;
  }

  @override
  void dispose() {
    _db.closeDB();
    super.dispose();
  }
}
