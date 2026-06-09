import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodsaver/db_model/database.dart';
import 'package:foodsaver/db_model/food_item.dart';
import 'package:foodsaver/db_model/recipe.dart';
import 'package:foodsaver/db_model/repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:foodsaver/common/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class MockDataBase extends Mock implements DataBase {}
class MockFlutterLocalNotificationsPlugin extends Mock implements FlutterLocalNotificationsPlugin {}

void main() {
  late Repository repository;
  late MockDataBase mockDb;
  late MockFlutterLocalNotificationsPlugin mockNotificationsPlugin;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));

    registerFallbackValue(FoodItem(
      name: 'test',
      dateAdded: DateTime.now(),
      expirationDate: DateTime.now(),
    ));
    registerFallbackValue(tz.TZDateTime.now(tz.local));
    registerFallbackValue(AndroidScheduleMode.exactAllowWhileIdle);
    registerFallbackValue(UILocalNotificationDateInterpretation.absoluteTime);
    registerFallbackValue(const NotificationDetails());
  });

  setUp(() {
    mockDb = MockDataBase();
    mockNotificationsPlugin = MockFlutterLocalNotificationsPlugin();
    
    NotificationService.internal(mockNotificationsPlugin);

    when(() => mockDb.retrieveFood()).thenAnswer((_) async => []);
    when(() => mockDb.getSetting(any())).thenAnswer((_) async => '1');
    when(() => mockNotificationsPlugin.cancelAll()).thenAnswer((_) async => {});

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (methodCall) async => null,
    );

    repository = Repository(mockDb);
  });

  group('Repository', () {
    test('refreshMatching correctly identifies matched ingredients', () async {
      final foodInPantry = [
        FoodItem(name: 'Milk', dateAdded: DateTime.now(), expirationDate: DateTime.now().add(const Duration(days: 1))),
      ];
      
      final recipes = [
        Recipe(
          recipeId: '1',
          title: 'Cereal',
          ingredients: [Ingredient(name: 'Milk', quantity: 'any', alternatives: [])],
          matchedIngredients: [],
          url: '', imageUrl: '', desc: '', prepTime: '', kcal_100g: '', preparation: [],
        ),
      ];

      when(() => mockDb.retrieveFood()).thenAnswer((_) async => foodInPantry);
      await repository.getFoods(); 
      
      repository.getAllRecipes().addAll(recipes);
      repository.refreshMatching();

      final matched = repository.getMatchedRecipes();
      expect(matched.length, 1);
      expect(matched.first.matchedIngredients.first.name, 'Milk');
    });

    test('refreshMatching is case-insensitive', () async {
       final foodInPantry = [
        FoodItem(name: 'milk', dateAdded: DateTime.now(), expirationDate: DateTime.now().add(const Duration(days: 1))),
      ];
      
      final recipe = Recipe(
          recipeId: '1',
          title: 'Cereal',
          ingredients: [Ingredient(name: 'MILK', quantity: 'any', alternatives: [])],
          matchedIngredients: [],
          url: '', imageUrl: '', desc: '', prepTime: '', kcal_100g: '', preparation: [],
      );

      when(() => mockDb.retrieveFood()).thenAnswer((_) async => foodInPantry);
      await repository.getFoods();
      
      repository.getAllRecipes().add(recipe);
      repository.refreshMatching();

      expect(repository.getMatchedRecipes().length, 1);
    });

    test('refreshMatching correctly identifies alternative matches', () async {
      final foodInPantry = [
        FoodItem(name: 'Soy Milk', dateAdded: DateTime.now(), expirationDate: DateTime.now().add(const Duration(days: 1))),
      ];

      final recipe = Recipe(
        recipeId: '2',
        title: 'Vegan Cereal',
        ingredients: [Ingredient(name: 'Milk', quantity: 'any', alternatives: ['Soy Milk', 'Almond Milk'])],
        matchedIngredients: [],
        url: '', imageUrl: '', desc: '', prepTime: '', kcal_100g: '', preparation: [],
      );

      when(() => mockDb.retrieveFood()).thenAnswer((_) async => foodInPantry);
      await repository.getFoods();

      repository.getAllRecipes().add(recipe);
      repository.refreshMatching();

      expect(repository.getMatchedRecipes().length, 1);
      expect(recipe.matchedIngredients.first.matchType, IngredientMatchType.alternative);
    });
  });
}
