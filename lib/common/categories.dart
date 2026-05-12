class Category {
  final String name;
  final String fileName;

  Category({
    required this.name,
    required this.fileName,
  });

  String get assetPath => 'assets/drawable/food_images/$fileName';

}

final List<Category> categories = [
  Category(name: 'nabiał', fileName: 'dairy.webp'),
  Category(name: 'mięso', fileName: 'meats.webp'),
  Category(name: 'chleb', fileName: 'bread.webp'),
  Category(name: 'marchew', fileName: 'carrot.webp'),
  Category(name: 'jajka', fileName: 'eggs.webp'),
  Category(name: 'olej', fileName: 'cooking_oil.webp'),
  Category(name: 'oliwa z oliwek', fileName: 'olive_oil.webp'),
  Category(name: 'filet z kurczaka', fileName: 'chicken_fillet.webp'),
  Category(name: 'pieczywo', fileName: 'pieczywo.webp'),
  Category(name: 'ziemniaki', fileName: 'potatoes.webp'),
  Category(name: 'bułki', fileName: 'rolls.webp'),
  Category(name: 'pomidor', fileName: 'tomatoes.webp'),
];
