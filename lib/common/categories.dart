class Category {
  final String name;
  final String assetPath;

  Category({
    required this.name,
    required this.assetPath,
  });
}

final List<Category> categories = [
  Category(name: 'Nabiał', assetPath: 'assets/drawable/food_images/dairy.webp'),
  Category(name: 'Mięso', assetPath: 'assets/drawable/food_images/meats.webp'),
  Category(name: 'Chleb', assetPath: 'assets/drawable/food_images/bread.webp'),
  Category(name: 'Marchew', assetPath: 'assets/drawable/food_images/carrot.webp'),
  Category(name: 'Jajka', assetPath: 'assets/drawable/food_images/eggs.webp'),
  Category(name: 'Olej', assetPath: 'assets/drawable/food_images/cooking_oil.webp'),
  Category(name: 'Oliwa z oliwek', assetPath: 'assets/drawable/food_images/olive_oil.webp'),
  Category(name: 'Filet z kurczaka', assetPath: 'assets/drawable/food_images/chicken_fillet.webp'),
  Category(name: 'Pieczywo', assetPath: 'assets/drawable/food_images/pieczywo.webp'),
  Category(name: 'Ziemniaki', assetPath: 'assets/drawable/food_images/potatoes.webp'),
  Category(name: 'Bułki', assetPath: 'assets/drawable/food_images/rolls.webp'),
  Category(name: 'Pomidor', assetPath: 'assets/drawable/food_images/tomatoes.webp'),
];
