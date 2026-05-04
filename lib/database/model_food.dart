import 'model_food_fields.dart';

class Food {
  late final int id;
  late final String name;
  late final String description;
  late final String img;
  late final DateTime dateAdded;
  late final DateTime dateExpiration;

  Food({
    required this.id,
    required this.name,
    required this.description,
    required this.img,
    required this.dateAdded,
    required this.dateExpiration,
  });

  Food.fromMap(Map<String, dynamic> result)
      : id = result[FoodFields.id],
        name = result[FoodFields.name],
        description = result[FoodFields.description],
        img = result[FoodFields.img],
        dateAdded = DateTime.parse(result[FoodFields.dateAdded] as String),
        dateExpiration = DateTime.parse(result[FoodFields.dateExpiration] as String);

  Map<String, Object> toMap() {
    return {
      FoodFields.id: id,
      FoodFields.name: name,
      FoodFields.description: description,
      FoodFields.img: img,
      FoodFields.dateAdded: dateAdded.toIso8601String(),
      FoodFields.dateExpiration: dateExpiration.toIso8601String()
    };
  }
}