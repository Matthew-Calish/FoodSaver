import 'dart:developer' as Logger;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:foodsaver/db_model/database.dart';
import 'package:foodsaver/db_model/food_item.dart';
import 'package:foodsaver/common/foodPresets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../common/navigation.dart';
import '../db_model/repository.dart';
import 'add&edit_food_screen.dart';

class FoodViewModel extends ChangeNotifier {

  final Repository _repository;

  FoodViewModel(this._repository){
    loadFoods();
  }

  List<FoodItem> _foods = [];
  List<FoodItem> get foods {
    List<FoodItem> filteredFoods;
    switch (_currentFilterOption) {
      case 'fresh':
        filteredFoods = _foods.where((item) => !item.isExpired).toList();
        break;
      case 'expired':
        filteredFoods = _foods.where((item) => item.isExpired).toList();
        break;
      case 'all':
      default:
        filteredFoods = List.from(_foods);
        break;
    }
    return filteredFoods;
  }

  String _currentSortOption = 'date_desc';
  String get currentSortOption => _currentSortOption;

  String _currentFilterOption = 'all';
  String get currentFilterOption => _currentFilterOption;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  FoodItem? _currentFood;
  FoodItem? get currentFood => _currentFood;
  set currentFood(FoodItem item) {
    _currentFood = item;
    _currentImageFile = item.imagePath != null ? File(item.imagePath!) : null;

    if(availableFoodPresets.any((c) => c.name == item.name)){
      _currentFoodPresetAssetPath = availableFoodPresets.firstWhere((c) => c.name == item.name).assetPath;
    }

    notifyListeners();
  }

  File? _currentImageFile;
  String? _currentFoodPresetAssetPath;

  File? get currentImageFile => _currentImageFile;
  String? get currentCategoryAssetPath => _currentFoodPresetAssetPath;

  List<FoodPreset> get availableFoodPresets => _repository.getAllFood();

  Future<void> loadFoods() async {
    _isLoading = true;
    notifyListeners();

    try {
      _foods = await _repository.getFoods();
      _applySorting();
      Logger.log("Start loading foods");
    } catch (e) {
      _errorMessage = e.toString();
      Logger.log(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteFood(int id) async {
    await _repository.deleteFood(id);
    await loadFoods();
  }

  Future<void> addOrUpdateFood({
    int? id,
    required String name,
    String? description,
    required DateTime dateAdded,
    required DateTime expirationDate,
  }) async {

    String? localImagePath;

    if (_currentImageFile != null){
      localImagePath = await saveImageLocally(_currentImageFile!);
    }

    FoodItem newFood = FoodItem(
      id: id,
      description: description,
      name: name,
      imagePath: localImagePath,
      dateAdded: dateAdded,
      expirationDate: expirationDate,
    );

    await _repository.addOrUpdateFood(newFood);
    await loadFoods();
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

  void checkAndSetName(String value) {

    final matches = availableFoodPresets.where((c) => c.name.toLowerCase() == value.trim().toLowerCase());

    final foundCategory = matches.isNotEmpty ? matches.first : null;

    _currentFoodPresetAssetPath = foundCategory?.assetPath;
    notifyListeners();

  }

  void setSortOption(String option) {
    _currentSortOption = option;
    _applySorting();
    notifyListeners();
  }

  void setFilterOption(String option) {
    _currentFilterOption = option;
    notifyListeners();
  }

  void _applySorting() {
    switch (_currentSortOption) {
      case 'date_asc':
        _foods.sort((a, b) => a.dateAdded.compareTo(b.dateAdded));
        break;
      case 'date_desc':
        _foods.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
        break;
      case 'exp_asc':
        _foods.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
        break;
      case 'exp_desc':
        _foods.sort((a, b) => b.expirationDate.compareTo(a.expirationDate));
        break;
      case 'alpha_asc':
        _foods.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'alpha_desc':
        _foods.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
    }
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
    animatedNavigation(context, const AddEditFoodScreen(), _addEditScreenDispose);
  }

  void _addEditScreenDispose(){
    _currentFood = null;
    _currentImageFile = null;
    _currentFoodPresetAssetPath = null;
  }

  @override
  void dispose() {
    super.dispose();
  }
}
