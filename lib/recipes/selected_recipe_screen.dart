import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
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
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _photoAndTitle(context, recipe),

            const SizedBox(height: 20),

            _mainInformationRow(recipe),

            const SizedBox(height: 25),

            _ingredientsGrid(context, recipe),

            const SizedBox(height: 25),

            _preparation(recipe),

            const SizedBox(height: 30),

            _sourceUrl(recipe),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _photoAndTitle(BuildContext context, Recipe recipe) {
    final bgColor = Theme.of(context).colorScheme.surfaceContainerLow;

    return Stack(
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
            child: const Icon(Icons.broken_image, color: Colors.grey, size: 50),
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
                    blurRadius: 7.0,
                    color: Colors.black87,
                    offset: Offset(0, 1),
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

    const double fontSize = 22;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            _headerText('składniki'),

            Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: fontSize,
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
            _headerText('czas'),
            Text(
              recipe.prepTime,
              style: TextStyle(
                fontSize: fontSize,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: Colors.lightGreen,
              ),
            ),
          ],
        ),

        Column(
          children: [
            _headerText('kcal/100g'),
            Text(
              recipe.kcal_100g,
              style: TextStyle(
                fontSize: fontSize,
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

  Widget _headerText(String text, {double fontSize = 13}) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: Colors.grey[500],
      ),
    );
  }

  Widget _ingredientsGrid(BuildContext context, Recipe recipe) {

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        spacing: 8.0,
        runSpacing: 8.0,
        children: recipe.ingredients.map((ingredient) {
          return _ingredientPill(context, ingredient, recipe.matchedIngredients.contains(ingredient));
        }).toList(),
      ),
    );
  }

  Widget _ingredientPill(BuildContext context, Ingredient ingredient, bool isMatched) {
    final bool hasExtraInfo = (ingredient.quantity != null && ingredient.quantity != "") ||
                               ingredient.alternatives.isNotEmpty;

    return GestureDetector(
      onTap: hasExtraInfo ? () => _showIngredientDetails(context, ingredient) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: dynamicGradientBoxDecoration(isMatched),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isMatched ? Icons.check : Icons.close,
              size: 18.0,
              color: isMatched ? Colors.white : Colors.black54,
            ),
            const SizedBox(width: 6.0),
            Text(
              ingredient.name[0].toUpperCase() + ingredient.name.substring(1),
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w700,
                color: isMatched ? Colors.white : Colors.black54,
              ),
            ),
            if (hasExtraInfo) ...[
              const SizedBox(width: 7.0),
              Icon(
                Icons.info_outline,
                size: 17.0,
                color: isMatched ? Colors.white : Colors.black54,
              ),
            ]
          ],
        ),
      ),
    );
  }

  void _showIngredientDetails(BuildContext context, Ingredient ingredient) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          titlePadding: const EdgeInsets.fromLTRB(24, 8, 8, 0),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  ingredient.name[0].toUpperCase() + ingredient.name.substring(1),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ingredient.quantity != null && ingredient.quantity != "") ...[
                const Text(
                  "Ilość / Proporcje:",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  ingredient.quantity!,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 16),
              ],
              if (ingredient.alternatives.isNotEmpty) ...[
                const Text(
                  "Zamienniki:",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                ...ingredient.alternatives.map((alt) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.swap_horiz, size: 16, color: Colors.orange),
                      const SizedBox(width: 8),
                      Text(alt, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                )),
              ],
            ],
          ),
        );
      },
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

        String quantityText;
        if (ingredient.quantity != null) {
          quantityText = '- ${ingredient.quantity}';
        } else {
          quantityText = '';
        }

        // return Padding(
        //   padding: const EdgeInsets.only(bottom: 12),
        //   child: Stack(
        //     alignment: Alignment.center,
        //     fit: StackFit.passthrough,
        //     children: [
        //
        //       foodSaverGradientContainer(
        //         borderRadius: 30,
        //         child: Padding(
        //             padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 17),
        //             child: SizedBox(width: 400, height: 50)
        //         )
        //       ),
        //
        //       Padding(
        //         padding: const EdgeInsets.symmetric(
        //           vertical: 8,
        //           horizontal: 17,
        //         ),
        //         child: Column(
        //           crossAxisAlignment: CrossAxisAlignment.start,
        //           children: [
        //             Row(
        //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //               children: [
        //                 Text(
        //                   ingredient.name[0].toUpperCase() +
        //                       ingredient.name.substring(1),
        //                   style: const TextStyle(
        //                     fontSize: 20,
        //                     fontWeight: FontWeight.w700,
        //                     color: Colors.white,
        //                   ),
        //                 ),
        //               ],
        //             ),
        //
        //             const SizedBox(height: 2),
        //
        //             Padding(
        //               padding: EdgeInsets.only(left: 5),
        //               child: Text(
        //                 quantityText,
        //                 style: const TextStyle(
        //                   fontSize: 16,
        //                   fontWeight: FontWeight.w700,
        //                   color: Colors.white,
        //                 ),
        //               ),
        //             ),
        //           ],
        //         ),
        //       ),
        //     ],
        //   ),
        // );

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: foodSaverGradientContainer(
              borderRadius: 30,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ingredient.name[0].toUpperCase() + ingredient.name.substring(1),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),



                    const SizedBox(height: 2),

                    Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Text(
                        quantityText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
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

  Widget _preparation(Recipe recipe) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20),
      itemCount: recipe.preparation.length,
      itemBuilder: (BuildContext context, int index) {
        final step = recipe.preparation[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _headerText('Krok ${index + 1}', fontSize: 21),

              const SizedBox(height: 10),

              Text(
                step,
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sourceUrl(Recipe recipe) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _headerText('Źródło'),
          const SizedBox(height: 8),

          InkWell(
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () async {
              final Uri url = Uri.parse(recipe.url);

              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              } else {
                debugPrint('Nie można otworzyć linku');
              }
            },
            child: Text(
              recipe.url,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.blue,
                decoration: TextDecoration.underline,
                decorationColor: Colors.blue,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
