


class Recipe {
  final String recipeId;
  final String title;
  final int matchedCount;
  final int totalCount;
  final int missingCount;
  final List<String> ingredients;
  final List<String> matchedIngredientsFlat;
  final String sourceUrl;
  final String imageUrl;
  final String description;
  final String prepTime;
  final String kcal100g;
  final String preparation;

  Recipe({
    required this.recipeId,
    required this.title,
    required this.matchedCount,
    required this.totalCount,
    required this.missingCount,
    required this.ingredients,
    required this.matchedIngredientsFlat,
    required this.sourceUrl,
    required this.imageUrl,
    required this.description,
    required this.prepTime,
    required this.kcal100g,
    required this.preparation,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      recipeId: json['recipe_id'] ?? 0,
      title: json['title'] ?? 'Brak nazwy',
      matchedCount: json['matched_count'] ?? 0,
      totalCount: json['total_count'] ?? 0,
      missingCount: json['missing_count'] ?? 0,
      ingredients: json['ingredients'] != null ? List<String>.from(json['ingredients']) : [],
      matchedIngredientsFlat: json['matched_ingredients_flat'] != null ? List<String>.from(json['matched_ingredients_flat']) : [],
      sourceUrl: json['source_url'] ?? '',
      imageUrl: json['image_url'] ?? '',
      description: json['description'] ?? '',
      prepTime: json['prep_time'] ?? '',
      kcal100g: json['kcal_100g'] ?? '',
      preparation: json['preparation'] ?? '',
    );
  }

}