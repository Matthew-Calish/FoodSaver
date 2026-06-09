import 'package:flutter_test/flutter_test.dart';
import 'package:foodsaver/db_model/food_item.dart';

void main() {
  group('FoodItem', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    test('daysLeft calculation for future date', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today,
        expirationDate: today.add(const Duration(days: 3)),
      );
      expect(food.daysLeft, 3);
    });

    test('daysLeft calculation for today', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today,
        expirationDate: today,
      );
      expect(food.daysLeft, 0);
    });

    test('daysLeft calculation for past date', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today.subtract(const Duration(days: 5)),
        expirationDate: today.subtract(const Duration(days: 2)),
      );
      expect(food.daysLeft, -2);
    });

    test('isExpired is true if daysLeft < 0', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today.subtract(const Duration(days: 5)),
        expirationDate: today.subtract(const Duration(days: 1)),
      );
      expect(food.isExpired, isTrue);
    });

    test('isExpired is false if daysLeft >= 0', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today,
        expirationDate: today,
      );
      expect(food.isExpired, isFalse);
    });

    test('formattedExpirationDate returns dd.mm.yyyy', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: DateTime(2023, 1, 1),
        expirationDate: DateTime(2023, 12, 31),
      );
      expect(food.formattedExpirationDate, '31.12.2023');
    });

    test('remainingLifePercentage returns 1.0 for brand new item', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today,
        expirationDate: today.add(const Duration(days: 10)),
      );
      expect(food.remainingLifePercentage, 1.0);
    });

    test('remainingLifePercentage returns 0.0 for expired item', () {
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today.subtract(const Duration(days: 10)),
        expirationDate: today.subtract(const Duration(days: 1)),
      );
      expect(food.remainingLifePercentage, 0.0);
    });

    test('remainingLifePercentage returns correct ratio', () {
      // Total 10 days, 5 days left -> 0.5
      final food = FoodItem(
        name: 'Milk',
        dateAdded: today.subtract(const Duration(days: 5)),
        expirationDate: today.add(const Duration(days: 5)),
      );
      expect(food.remainingLifePercentage, 0.5);
    });
  });
}
