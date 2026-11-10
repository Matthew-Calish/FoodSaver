import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'add&edit_food_screen.dart';
import 'food_draft.dart';

/// Zarządza sesją dodawania / edycji produktów.
/// Przechowuje informacje o wszystkich dodanych lub edytowanych produktach.
/// Współdzielony przez live_detection_screen i add&edit_food_screen.

class FoodAddingSessionViewModel extends ChangeNotifier {
  final List<FoodDraft> _drafts = [];
  List<FoodDraft> get drafts => List.unmodifiable(_drafts);

  int get count => _drafts.length;
  bool get hasDrafts => _drafts.isNotEmpty;

  int _index = 0;
  int get index => _index;

  bool get hasPrevious => _index > 0;
  bool get isLast => _index == _drafts.length - 1;
  FoodDraft get currentDraft => _drafts[_index];

  bool _isEditingMode = false;
  bool get isEditingMode => _isEditingMode;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  /// Czy jest cokolwiek, co zostałoby utracone przy wyjściu z ekranu.
  bool get hasUnsavedData => _drafts.any((d) => !d.isBlank);

  /// Używane przy dodawaniu produktów
  void startNewSession() {
    _drafts.clear();

    _index = 0;
    _isEditingMode = false;
    _isSaving = false;

    notifyListeners();
  }

  /// Używanie przy edytowaniu produktów
  void startExistingFoodEditing(FoodDraft draft) {
    _drafts
      ..clear()
      ..add(draft);

    _index = 0;
    _isEditingMode = true;
    _isSaving = false;

    notifyListeners();
  }

  void setSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  /// Dodaje produkt rozpoznany przez model (kamera).
  void addDetected({required String name, required String label, required double confidence, required File image}) {
    _drafts.add(
      FoodDraft(name: name, detectedLabel: label, confidence: confidence, imageFile: image, isNewImage: true),
    );

    notifyListeners();
  }

  /// Dodaje pusty produkt i przechodzi do niego.
  void addEmptyDraft() {
    _drafts.add(FoodDraft());
    _index = _drafts.length - 1;

    notifyListeners();
  }

  void goPrevious() {
    if (!hasPrevious) return;
    _index--;
    notifyListeners();
  }

  /// Na ostatnim produkcie "Następny" tworzy nowy pusty (ręczne dodawanie wielu).
  void goNext() {
    if (isLast) _drafts.add(FoodDraft());
    _index++;
    notifyListeners();
  }

  void removeCurrent() {
    if (_drafts.isEmpty) return;
    _drafts.removeAt(_index);
    if (_drafts.isEmpty) _drafts.add(FoodDraft());
    _index = _index.clamp(0, _drafts.length - 1);
    notifyListeners();
  }

  /// Czyści puste szkice i sprawdza resztę.
  /// Zwraca indeks pierwszego niepoprawnego produktu albo null, gdy wszystko OK.
  int? validateForSave() {
    if (_drafts.length > 1) {
      _drafts.removeWhere((d) => d.isBlank); // puste wpisy po kliknięciu "Następny"
      if (_drafts.isEmpty) _drafts.add(FoodDraft());
    }
    _index = _index.clamp(0, _drafts.length - 1);

    int? firstBad;
    for (var i = 0; i < _drafts.length; i++) {
      if (!_drafts[i].isValid) {
        _drafts[i].showErrors = true;
        firstBad ??= i;
      }
    }
    if (firstBad != null) _index = firstBad; // przeskocz do błędnego produktu
    notifyListeners();
    return firstBad;
  }

  // Celowo BRAK metody clear() wywoływanej po zapisie: ekran jeszcze się buduje
  // podczas animacji zamknięcia. Reset następuje w startNewSession()/startEditing().
}
