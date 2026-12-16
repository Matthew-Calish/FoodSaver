import 'food_item.dart';
import 'food_fields.dart';
import 'package:sqflite/sqflite.dart';

class DataBase {
  static final DataBase _instance = DataBase._internal();
  static Database? _database;
  //static final Logger _logger = Logger();

  DataBase._internal();

  factory DataBase() {
    return _instance;
  }

  Future<Database> initializeDB() async {
    if (_database != null) {
      return _database!;
    }

    String databasePath = await getDatabasesPath();
    final path = '$databasePath/food_db.db';

    _database = await openDatabase(
      path,
      version: 2, // Podbijamy wersję, aby wymusić onUpgrade
      onCreate: _createDatabase,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
      ''');
      await db.insert('settings', {'key': 'notification_days', 'value': '1'}, 
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<void> closeDB() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<void> _createDatabase(Database db, int version) async{
    await db.execute('''
    CREATE TABLE ${FoodFields.tableName}(
    ${FoodFields.id} ${FoodFields.typeId},
    ${FoodFields.name} ${FoodFields.typeText},
    ${FoodFields.description} ${FoodFields.typeTextNullable},
    ${FoodFields.imagePath} ${FoodFields.typeTextNullable},
    ${FoodFields.dateAdded} ${FoodFields.typeText},
    ${FoodFields.dateExpiration} ${FoodFields.typeText}
    )
    ''');

    await db.execute('''
    CREATE TABLE settings (
      key TEXT PRIMARY KEY,
      value TEXT
    )
    ''');

    await db.insert('settings', {'key': 'notification_days', 'value': '1'});
  }

  Future<int> insertFood(FoodItem food) async {
    try {
      final Database db = await initializeDB();

      return await db.insert(
          FoodFields.tableName,
          food.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace
      );
    } catch (e) {
      print('Error inserting food: $e');
      return 0;
    }
  }

  Future<List<FoodItem>> retrieveFood() async {
    try {
      final Database db = await initializeDB();
      final List<Map<String, Object?>> queryResult = await db.query(FoodFields.tableName);
      return queryResult.map((e) => FoodItem.fromMap(e)).toList();
    } catch (e) {
      // _logger.e('Error retrieving students: $e');
      print('Error retrieving students: $e');
      return [];
    }
  }

  Future<void> deleteFood(int id) async {
    try {
      final db = await initializeDB();
      await db.delete(
        FoodFields.tableName,
        where: "${FoodFields.id} = ?",
        whereArgs: [id],
      );
    } catch (e) {
      // _logger.e('Error deleting student: $e');
      print('Error deleting student: $e');

    }
  }

  Future<int> updateFood(FoodItem f) async {
    try {
      final db = await initializeDB();
      return await db.update(
        FoodFields.tableName,
        f.toMap(),
        where: "${FoodFields.id} = ?",
        whereArgs: [f.id],
      );
    } catch (e) {
      //_logger.e('Error updating student: $e');
      print('Error updating student: $e');
      return 0;
    }
  }

  Future<String?> getSetting(String key) async {
    final db = await initializeDB();
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (maps.isNotEmpty) {
      return maps.first['value'] as String?;
    }
    return null;
  }

  Future<void> saveSetting(String key, String value) async {
    final db = await initializeDB();
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }



}