import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodsaver/common/foodPresets.dart';
import 'package:foodsaver/db_model/food_item.dart';
import 'package:foodsaver/db_model/repository.dart';
import 'package:foodsaver/food/food_viewmodel.dart';
import 'package:mocktail/mocktail.dart';

class MockRepository extends Mock implements Repository {}

void main() {
  late FoodViewModel viewModel;
  late MockRepository mockRepository;

  setUp(() {
    mockRepository = MockRepository();
    
    when(() => mockRepository.getAllFood()).thenReturn([
      FoodPreset(name: 'Milk', fileName: 'dairy.webp'),
    ]);

    when(() => mockRepository.getFoods()).thenAnswer((_) async => []);

    viewModel = FoodViewModel(mockRepository);
  });

  group('FoodViewModel', () {
    test('initial state handles loading correctly', () async {
      await viewModel.loadFoods(); 
      expect(viewModel.isLoading, isFalse);
    });

    test('loadFoods updates foods and sets isLoading to false', () async {
      final foods = [
        FoodItem(name: 'Apple', dateAdded: DateTime.now(), expirationDate: DateTime.now()),
      ];
      when(() => mockRepository.getFoods()).thenAnswer((_) async => foods);

      await viewModel.loadFoods();

      expect(viewModel.foods, foods);
      expect(viewModel.isLoading, isFalse);
    });

    test('loadFoods handles errors', () async {
      when(() => mockRepository.getFoods()).thenThrow(Exception('DB Error'));

      await viewModel.loadFoods();

      expect(viewModel.errorMessage, contains('DB Error'));
      expect(viewModel.isLoading, isFalse);
    });

    test('deleteFood calls repository and reloads', () async {
      when(() => mockRepository.deleteFood(any())).thenAnswer((_) async => {});
      when(() => mockRepository.getFoods()).thenAnswer((_) async => []);

      await viewModel.deleteFood(1);

      verify(() => mockRepository.deleteFood(1)).called(1);
      verify(() => mockRepository.getFoods()).called(greaterThan(0));
    });

    test('getProgressColor returns green-ish for 5+ days', () {
      expect(viewModel.getProgressColor(10).value, Colors.green.value);
      expect(viewModel.getProgressColor(5).value, Colors.yellow.value);
    });

    test('getProgressColor returns correct colors for lower ranges', () {
      final colorAt1 = viewModel.getProgressColor(1);
      expect(colorAt1.value, isNot(Colors.green.value));
      expect(colorAt1.value, isNot(Colors.red.value));
    });

    test('getProgressColor returns dark red for expired', () {
      expect(viewModel.getProgressColor(0).value, Colors.red.shade900.value);
      expect(viewModel.getProgressColor(-1).value, Colors.red.shade900.value);
    });

    test('checkAndSetName updates asset path if match found', () {
      viewModel.checkAndSetName('pomidor');
      expect(viewModel.currentCategoryAssetPath, contains('tomatoes.webp'));
    });

    test('checkAndSetName clears asset path if no match found', () {
      viewModel.checkAndSetName('Unknown');
      expect(viewModel.currentCategoryAssetPath, isNull);
    });
  });
}
