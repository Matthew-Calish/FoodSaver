import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../common/widgets.dart';
import '../db_model/recipe.dart';
import 'recipes_viewmodel.dart';

class SelectedRecipeScreen extends StatelessWidget {
  const SelectedRecipeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipesViewModel>();
    final recipe = viewModel.selectedRecipe!;

    return Scaffold(
      appBar: secondaryScreenAppBar(context, "Szczegóły przepisu"),
      body: _buildBody(context, recipe),
    );
  }

  Widget _buildBody(BuildContext context, Recipe recipe) {
    final bgColor = Theme.of(context).colorScheme.surfaceContainerLow;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Card(
        child: Column(
          // crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                Image.network(
                  recipe.imageUrl,
                  height: 220.0,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 220.0,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                      size: 50,
                    ),
                  ),
                ),

                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 150.0,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.8, 0.95, 1.0],
                        colors: [
                          bgColor.withOpacity(0.0),
                          bgColor.withOpacity(0.94),
                          bgColor.withOpacity(0.99),
                          bgColor,
                        ],
                      ),
                    ),
                  ),
                ),

                Positioned(
                  bottom: 1,
                  left: 1,
                  right: 1,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 15),
                    child: Text(
                      recipe.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        shadows: [
                          Shadow(
                            blurRadius: 10.0,
                            color: Colors.black87,
                            offset: Offset(2, 2),
                          ),
                        ],
                        height: 1,
                        fontSize: 45.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _mainInformationRow(recipe),

            const SizedBox(height: 20),

            _ingredientsList(recipe),

            const SizedBox(height: 200),
          ],
        ),
      ),
    );
  }

  Widget _mainInformationRow(Recipe recipe) {
    final totalIngredients = recipe.ingredients.length;
    final matchedIngredients = recipe.matchedIngredients.length;

    final bool hasAllIngredients =
        matchedIngredients == totalIngredients && totalIngredients > 0;
    final Color ingredientsColor = hasAllIngredients
        ? Colors.lightGreen
        : Colors.orange;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            _mainInformationRowText('składniki'),

            Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 23.0,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
                children: [
                  TextSpan(
                    text: '$matchedIngredients',
                    style: TextStyle(color: ingredientsColor),
                  ),
                  TextSpan(
                    text: ' / $totalIngredients',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),

        Column(
          children: [
            _mainInformationRowText('czas'),
            Text(
              recipe.prepTime,
              style: TextStyle(
                fontSize: 23.0,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: Colors.lightGreen,
              ),
            ),
          ],
        ),

        Column(
          children: [
            _mainInformationRowText('kcal/100g'),
            Text(
              recipe.kcal_100g,
              style: TextStyle(
                fontSize: 23.0,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              ),
            ),
          ],
        ),

      ],
    );
  }

  Widget _mainInformationRowText(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Colors.grey[500],
      ),
    );
  }

  Widget _ingredientsList(Recipe recipe) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: recipe.ingredients.length,
      itemBuilder: (BuildContext context, int index) {
        final ingredient = recipe.ingredients[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: foodSaverGradientContainer(
              borderRadius: 30,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                child: Row(
                  children: [
                    Text(
                      ingredient[0].toUpperCase() + ingredient.substring(1),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
          )
        );
      },
    );
  }
}
