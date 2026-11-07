import 'dart:developer' as Logger;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:foodsaver/database/food_item.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../common/navigation.dart';
import '../../database/repository.dart';
import '../add&edit/add&edit_food_screen.dart';
import '../add&edit/add_food_session_viewmodel.dart';
import '../../common/foodPresets.dart';
import '../add&edit/food_draft.dart';
import '../live_detection/liveDetection_screen.dart';

class FoodViewModel extends ChangeNotifier {
  final Repository _repository;

  FoodViewModel(this._repository) {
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
    notifyListeners();
  }

  // Zachowane dla ewentualnych innych ekranów (np. szczegóły produktu).
  // Wyliczane z currentFood, nie są już przechowywane osobno.
  File? get currentImageFile =>
      _currentFood?.imagePath != null ? File(_currentFood!.imagePath!) : null;

  String? get currentCategoryAssetPath => _currentFood == null
      ? null
      : FoodPreset.match(_currentFood!.name)?.assetPath;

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

  // ---------------------------------------------------------------------------
  // Dodawanie / edycja (na podstawie szkiców z AddFoodSessionViewModel)
  // ---------------------------------------------------------------------------

  /// Ikona kategorii dla danej nazwy (czysta funkcja, bez stanu).
  String? categoryAssetPathFor(String name) =>
      FoodPreset.match(name)?.assetPath;

  /// Robi zdjęcie systemowym aparatem. Nie zapisuje nic w stanie VM.
  Future<File?> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    return picked == null ? null : File(picked.path);
  }

  /// Zapisuje wszystkie szkice do bazy (dodawanie nowych i aktualizacja istniejących).
  /// Szkice już zapisane (draft.saved) są pomijane, więc ponowna próba po błędzie
  /// nie tworzy duplikatów. Rzuca wyjątek, jeśli zapis się nie powiódł.
  Future<void> addFoods(List<FoodDraft> drafts) async {
    try {
      for (var i = 0; i < drafts.length; i++) {
        final d = drafts[i];
        if (d.saved) continue;

        // Zdjęcie kopiujemy tylko, jeśli jest nowe; przy edycji bez zmiany zostaje stara ścieżka.
        String? imagePath = d.imageFile?.path;
        if (d.imageChanged && d.imageFile != null) {
          imagePath = await saveImageLocally(d.imageFile!, suffix: i);
        }

        await _repository.addOrUpdateFood(
          FoodItem(
            id: d.existingId,
            description: d.description,
            name: d.name.trim().toLowerCase(),
            imagePath: imagePath,
            dateAdded: d.purchaseDate,
            expirationDate: d.expirationDate!,
          ),
        );
        d.saved = true;

        // Przy zmianie zdjęcia w edycji usuwamy stary, osierocony plik.
        if (d.imageChanged &&
            d.originalImagePath != null &&
            d.originalImagePath != imagePath) {
          try {
            await File(d.originalImagePath!).delete();
          } catch (_) {}
        }
      }
    } finally {
      await loadFoods(); // raz na końcu; pokazuje też częściowo zapisane produkty
    }
  }

  Future<String> saveImageLocally(File cameraImage, {int suffix = 0}) async {
    final directory = await getApplicationDocumentsDirectory();

    final fileName =
        'food_${DateTime.now().microsecondsSinceEpoch}_$suffix.jpg';

    final savedImagePath = '${directory.path}/$fileName';

    await cameraImage.copy(savedImagePath);

    return savedImagePath;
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
        _foods.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case 'alpha_desc':
        _foods.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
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

  void goToAddEditFoodScreen(BuildContext context) {
    final session = context.read<AddFoodSessionViewModel>();
    final item = _currentFood;

    if (item != null) {
      // Edycja istniejącego produktu.

      session.startEditing(FoodDraft.fromItem(item));
      animatedNavigation(
        context,
        const AddEditFoodScreen(),
        _addEditScreenDispose,
      );
    } else {
      // Dodawanie nowego produktu. Defaultowo poprzez live detection.

      session.startNewSession();
      animatedNavigation(
        context,
        const FoodLiveDetectionScreen(),
        _addEditScreenDispose,
      );
    }
  }

  void _addEditScreenDispose() {
    _currentFood = null;
  }

  @override
  void dispose() {
    super.dispose();
  }
}
