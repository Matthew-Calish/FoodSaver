import 'package:flutter_test/flutter_test.dart';
import 'package:foodsaver/database/recipe.dart';
import 'package:foodsaver/database/repository.dart';
import 'package:foodsaver/recipes/filter_options.dart';
import 'package:foodsaver/recipes/recipes_viewmodel.dart';
import 'package:mocktail/mocktail.dart';

class MockRepository extends Mock implements Repository {}

void main() {
  late RecipesViewModel viewModel;
  late MockRepository mockRepository;

  setUp(() {
    mockRepository = MockRepository();
    
    // Default mocks for constructor and _fetchRecipes
    when(() => mockRepository.addListener(any())).thenReturn(null);
    when(() => mockRepository.fetchAllRecipes()).thenAnswer((_) async => {});
    when(() => mockRepository.getMatchedRecipes()).thenReturn([]);
    when(() => mockRepository.getAllRecipes()).thenReturn([]);

    viewModel = RecipesViewModel(mockRepository);
  });

  group('RecipesViewModel', () {
    test('recipes getter filters by search text', () {
      final recipes = [
        Recipe(
          recipeId: '1', title: 'Pancakes', ingredients: [], matchedIngredients: [],
          url: '', imageUrl: '', desc: '', prepTime: '', kcal_100g: '', preparation: [],
        ),
        Recipe(
          recipeId: '2', title: 'Omelette', ingredients: [], matchedIngredients: [],
          url: '', imageUrl: '', desc: '', prepTime: '', kcal_100g: '', preparation: [],
        ),
      ];

      when(() => mockRepository.getAllRecipes()).thenReturn(recipes);
      viewModel.filterRecipes(FilterOption.wszystko);

      viewModel.recipeSearchController.text = 'Pan';
      
      expect(viewModel.recipes.length, 1);
      expect(viewModel.recipes.first.title, 'Pancakes');
    });

    test('recipes getter respects FilterOption.dopasowane', () {
      final matchedRecipes = [
        Recipe(
          recipeId: '1', title: 'Matched', ingredients: [], matchedIngredients: [Ingredient(name: 'test', quantity: '', alternatives: [])],
          url: '', imageUrl: '', desc: '', prepTime: '', kcal_100g: '', preparation: [],
        ),
      ];

      when(() => mockRepository.getMatchedRecipes()).thenReturn(matchedRecipes);
      
      viewModel.filterRecipes(FilterOption.dopasowane);
      
      expect(viewModel.recipes, matchedRecipes);
    });

    test('loadRecipes handles errors correctly', () async {
      when(() => mockRepository.fetchAllRecipes()).thenThrow(Exception('Firebase Error'));

      // Re-trigger fetch or rely on constructor. Let's trigger manually to be sure.
      // fetchRecipes is private, but it's called in constructor. 
      // We can use a fresh viewModel for this.
      final vmWithError = RecipesViewModel(mockRepository);
      
      // Wait for the async constructor call to finish if possible, 
      // or just wait for next tick.
      await Future.delayed(Duration.zero); 

      expect(vmWithError.errorMessage, contains('Firebase Error'));
      expect(vmWithError.isLoading, isFalse);
    });
  });
}
