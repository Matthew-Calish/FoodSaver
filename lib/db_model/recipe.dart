

class Recipe {
  final String recipeId;
  final String title;
  final String desc;
  final String prepTime;
  final String kcal_100g;
  final List<Ingredient> ingredients;
  final List<Ingredient> matchedIngredients;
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

}

class Ingredient {
  final String name;
  final String? quantity;
  final List<String> alternatives;

  Ingredient({
    required this.name,
    required this.quantity,
    required this.alternatives,

  });

  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      name: map['name'] ?? '',
      quantity: map['quantity'].toString(),
      alternatives: List<String>.from(map['alternatives'] ?? []),
    );
  }

}