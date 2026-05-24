


class Recipe {
  final int? id;
  final String name;
  final String shortDesc;
  final List<String> ingredients;
  final String? imagePath;
  final String prepTime;

  Recipe({
    this.id,
    required this.name,
    required this.shortDesc,
    required this.ingredients,
    this.imagePath,
    required this.prepTime,
  });
}