class FoodPreset {
  final String name;
  final String? fileName;

  FoodPreset({
    required this.name,
    required this.fileName,
  });

  String? get assetPath => fileName != null ? 'assets/drawable/food_images/$fileName' : null;

  static FoodPreset? match(String name) {
    name = name.toLowerCase();
    for (var preset in foodPresets) {
      final presetName = preset.name.toLowerCase();
      if (name.contains(presetName) || presetName.contains(name)) {
        return preset;
      }
    }
    return null;
  }

}

final List<FoodPreset> foodPresets = [
  FoodPreset(name: 'nabiał', fileName: 'dairy.webp'),
  FoodPreset(name: 'mleko', fileName: 'dairy.webp'),
  FoodPreset(name: 'mięso', fileName: 'meats.webp'),
  FoodPreset(name: 'chleb', fileName: 'bread.webp'),
  FoodPreset(name: 'marchew', fileName: 'carrot.webp'),
  FoodPreset(name: 'jajka', fileName: 'eggs.webp'),
  FoodPreset(name: 'jajko', fileName: 'eggs.webp'),
  FoodPreset(name: 'olej', fileName: 'cooking_oil.webp'),
  FoodPreset(name: 'oliwa z oliwek', fileName: 'olive_oil.webp'),
  FoodPreset(name: 'filet z kurczaka', fileName: 'chicken_fillet.webp'),
  FoodPreset(name: 'kurczak', fileName: 'chicken_fillet.webp'),
  FoodPreset(name: 'pieczywo', fileName: 'pieczywo.webp'),
  FoodPreset(name: 'ziemniaki', fileName: 'potatoes.webp'),
  FoodPreset(name: 'ziemniak', fileName: 'potatoes.webp'),
  FoodPreset(name: 'bułki', fileName: 'rolls.webp'),
  FoodPreset(name: 'bułka', fileName: 'rolls.webp'),
  FoodPreset(name: 'pomidor', fileName: 'tomatoes.webp'),
];
