import 'dart:ui';

/// Obiekt detekcji z modelu.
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
