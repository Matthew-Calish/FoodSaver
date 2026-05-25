import 'package:flutter/material.dart';
import 'package:foodsaver/recipes/scraping/recipe.dart';
import 'recipes_viewmodel.dart';

class RecipeCard extends StatelessWidget {
  final RecipesViewModel viewModel;
  final Recipe recipe;

  const RecipeCard({super.key, required this.recipe, required this.viewModel});

  @override
  Widget build(BuildContext context) {

    final totalIngredients = recipe.ingredients.length;
    final matchedIngredients = 2;


    final bool hasAllIngredients = matchedIngredients == totalIngredients;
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

            Stack(
              children: [
                Image.network(
                  recipe.imagePath ?? '',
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
              ],
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 10, 16.0, 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 23.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    recipe.shortDesc,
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'SKŁADNIKI',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[500],
                            ),
                          ),
                          Text(
                            'CZAS PRZYGOTOWANIA',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 2),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text.rich(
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
                          ),

                          Text(
                            recipe.prepTime,
                            style: const TextStyle(
                              fontSize: 19.0,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: Colors.lightGreen,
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
