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
      version: 1,
      onCreate: _createDatabase,
    );
    return _database!;
  }

  Future<void> closeDB() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<void> _createDatabase(Database db, int version) async{
    return await db.execute('''
    CREATE TABLE ${FoodFields.tableName}(
    ${FoodFields.id} ${FoodFields.typeId},
    ${FoodFields.name} ${FoodFields.typeText},
    ${FoodFields.description} ${FoodFields.typeText},
    ${FoodFields.img} ${FoodFields.typeText},
    ${FoodFields.dateAdded} ${FoodFields.typeText},
    ${FoodFields.dateExpiration} ${FoodFields.typeText}
    )
    ''');
  }

  Future<int> insertFood(List<FoodItem> food) async {
    int result = 0;
    try {
      final Database db = await initializeDB();
      for(var f in food) {
        result = await db.insert(FoodFields.tableName, f.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (e) {
      // _logger.e('Error inserting students: $e');
      print('Error inserting students: $e');
    }
    return result;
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


}