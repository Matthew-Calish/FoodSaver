import 'dart:io';

import 'package:flutter/foundation.dart';

import 'food_draft.dart';

/// Trzyma listę szkiców produktów i aktualny indeks.
/// Współdzielony przez ekran kamery i ekran formularza (rejestracja w MultiProvider).
class AddFoodSessionViewModel extends ChangeNotifier {
  final List<FoodDraft> _drafts = [];
  int _index = 0;
  bool _isEditing = false;
  bool _isSaving = false;

  List<FoodDraft> get drafts => List.unmodifiable(_drafts);
  FoodDraft get current => _drafts[_index];
  int get index => _index;
  int get count => _drafts.length;
  bool get hasDrafts => _drafts.isNotEmpty;
  bool get hasPrevious => _index > 0;
  bool get isLast => _index == _drafts.length - 1;
  bool get isEditing => _isEditing;
  bool get isSaving => _isSaving;

  /// Czy jest cokolwiek, co zostałoby utracone przy wyjściu z ekranu.
  bool get hasUnsavedData => _drafts.any((d) => !d.isBlank);

  void startNewSession() {
    _drafts.clear();
    _index = 0;
    _isEditing = false;
    _isSaving = false;
    notifyListeners();
  }

  void startEditing(FoodDraft draft) {
    _drafts
      ..clear()
      ..add(draft);
    _index = 0;
    _isEditing = true;
    _isSaving = false;
    notifyListeners();
  }

  void setSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  /// Dodaje produkt rozpoznany przez model (kamera).
  void addDetected({
    required String name,
    required String label,
    required double confidence,
    required File image,
  }) {
    _drafts.add(FoodDraft(
      name: name,
      detectedLabel: label,
      confidence: confidence,
      imageFile: image,
      imageChanged: true,
    ));
    notifyListeners();
  }

  /// Dodaje pusty produkt i przechodzi do niego.
  void addEmpty() {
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
