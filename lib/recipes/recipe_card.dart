import 'package:flutter/material.dart';
import 'package:foodsaver/database/recipe.dart';
import 'package:foodsaver/recipes/recipes_viewmodel.dart';

class RecipeCard extends StatelessWidget {
  final RecipesViewModel viewModel;
  final Recipe recipe;

  const RecipeCard({super.key, required this.recipe, required this.viewModel});

  @override
  Widget build(BuildContext context) {

    final totalIngredients = recipe.ingredients.length;
    final matchedIngredients = recipe.matchedIngredients.length;

    final bool hasAllIngredients = matchedIngredients == totalIngredients && totalIngredients > 0;
    final Color ingredientsColor = hasAllIngredients
        ? Colors.lightGreen
        : Colors.orange;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        viewModel.selectRecipe(recipe);
        viewModel.goToSelectedRecipeScreen(context);
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [

          Image.network(
            recipe.imageUrl,
            height: 150.0,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 150.0,
              width: double.infinity,
              color: Colors.grey[300],
              child: const Icon(
                Icons.broken_image,
                color: Colors.grey,
                size: 50,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 10, 16.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: const TextStyle(
                    fontSize: 23.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),

                Text(
                  recipe.desc,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),

                  const SizedBox(height: 16.0),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'SKŁADNIKI',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey[500],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'CZAS PRZYGOTOWANIA',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey[500],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 2),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontSize: 19.0,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey[800],
                                ),
                                children: [
                                  TextSpan(
                                    text: '$matchedIngredients',
                                    style: TextStyle(
                                      color: ingredientsColor,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' / $totalIngredients',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              recipe.prepTime,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 19.0,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                                color: Colors.lightGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
