class FoodFields {
  static const String tableName = 'food_db';

  static const String id = 'id';
  static const String name = 'food_name';
  static const String description = 'food_desc';
  static const String category = 'food_category';
  static const String imagePath = 'food_image_path';
  static const String dateAdded = 'date_added';
  static const String dateExpiration = 'date_expiration';

  static const String typeInt = 'INTEGER NOT NULL';
  static const String typeText = 'TEXT NOT NULL';
  static const String typeTextNullable = 'TEXT';
  static const String typeId = 'INTEGER PRIMARY KEY AUTOINCREMENT';
}