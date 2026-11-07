import 'package:flutter_test/flutter_test.dart';
import 'package:foodsaver/database/recipe.dart';

void main() {
  group('Ingredient', () {
    test('fromMap parses data correctly', () {
      final map = {
        'name': 'Milk',
        'quantity': '200ml',
        'alternatives': ['Soy Milk', 'Almond Milk']
      };

      final ingredient = Ingredient.fromMap(map);

      expect(ingredient.name, 'Milk');
      expect(ingredient.quantity, '200ml');
      expect(ingredient.alternatives, ['Soy Milk', 'Almond Milk']);
    });

    test('fromMap handles missing quantity and alternatives', () {
      final map = {
        'name': 'Water',
      };

      final ingredient = Ingredient.fromMap(map);

      expect(ingredient.name, 'Water');
      expect(ingredient.quantity, isNull);
      expect(ingredient.alternatives, isEmpty);
    });
  });
}
