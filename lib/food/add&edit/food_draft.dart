import 'dart:io';

import '../../database/food_item.dart';

/// Szkic jednego produktu w trakcie dodawania/edycji.
/// Żyje w AddFoodSessionViewModel do momentu zapisu do bazy.
class FoodDraft {
  FoodDraft({
    this.name = '',
    this.description = '',
    DateTime? purchaseDate,
    this.expirationDate,
    this.imageFile,
    this.imageChanged = false,
    this.originalImagePath,
    this.detectedLabel,
    this.confidence,
    this.existingId,
  })  : uid = _nextUid++,
        purchaseDate = purchaseDate ?? DateTime.now();

  static int _nextUid = 0;

  /// Klucz widgetu formularza (to NIE jest id z bazy).
  final int uid;

  /// Id z bazy, tylko przy edycji istniejącego produktu.
  final int? existingId;

  String name;
  String description;
  DateTime purchaseDate;
  DateTime? expirationDate;

  File? imageFile;

  /// true = plik jest tymczasowy (kamera/picker) i trzeba go skopiować do
  /// katalogu aplikacji przy zapisie. false = plik już jest zapisany w bazie.
  bool imageChanged;

  /// Ścieżka zdjęcia, które było w bazie przed edycją (żeby usunąć osierocony plik).
  final String? originalImagePath;

  /// Etykieta zwrócona przez model (null przy produktach dodanych ręcznie).
  final String? detectedLabel;
  final double? confidence;

  /// Czy pokazywać błędy walidacji (po pierwszej próbie zapisu).
  bool showErrors = false;

  /// Czy ten szkic został już zapisany do bazy (ochrona przed duplikatami
  /// przy ponownym kliknięciu "Zapisz" po częściowym błędzie).
  bool saved = false;

  bool get isValid => name.trim().isNotEmpty && expirationDate != null;

  bool get isBlank =>
      name.trim().isEmpty &&
      description.trim().isEmpty &&
      expirationDate == null &&
      imageFile == null;

  factory FoodDraft.fromItem(FoodItem item) => FoodDraft(
        existingId: item.id,
        name: item.name,
        description: item.description ?? '',
        purchaseDate: item.dateAdded,
        expirationDate: item.expirationDate,
        imageFile: item.imagePath != null ? File(item.imagePath!) : null,
        originalImagePath: item.imagePath,
      );
}
