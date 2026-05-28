


class Recipe {
  final String recipeId;
  final String title;
  final String desc;
  final String prepTime;
  final String kcal_100g;
  final List<String> ingredients;
  final List<String> matchedIngredients;
  final List<String> preparation;
  final String url;
  final String imageUrl;

  Recipe({
    required this.recipeId,
    required this.title,
    required this.ingredients,
    required this.url,
    required this.imageUrl,
    required this.desc,
    required this.prepTime,
    required this.kcal_100g,
    required this.preparation,
    required this.matchedIngredients,
  });

  // factory Recipe.fromJson(Map<String, dynamic> json) {
  //   return Recipe(
  //     recipeId: json['recipe_id'] ?? 0,
  //     title: json['title'] ?? 'Brak nazwy',
  //     matchedCount: json['matched_count'] ?? 0,
  //     totalCount: json['total_count'] ?? 0,
  //     missingCount: json['missing_count'] ?? 0,
  //     ingredients: json['ingredients'] != null ? List<String>.from(json['ingredients']) : [],
  //     matchedIngredientsFlat: json['matched_ingredients_flat'] != null ? List<String>.from(json['matched_ingredients_flat']) : [],
  //     sourceUrl: json['source_url'] ?? '',
  //     imageUrl: json['image_url'] ?? '',
  //     description: json['description'] ?? '',
  //     prepTime: json['prep_time'] ?? '',
  //     kcal100g: json['kcal_100g'] ?? '',
  //     preparation: json['preparation'] ?? '',
  //   );
  // }

}