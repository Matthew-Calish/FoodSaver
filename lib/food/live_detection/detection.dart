import 'dart:ui';

/// Jedna detekcja z modelu.
/// [boundingBox] jest znormalizowany (0..1) w układzie obrazu ustawionego PIONOWO.

class Detection {
  const Detection({
    required this.label,
    required this.confidence,
    required this.boundingBox,
  });

  final String label;
  final double confidence;
  final Rect boundingBox;
}
