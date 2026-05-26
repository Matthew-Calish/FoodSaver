import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'recipes_viewmodel.dart';

class SelectedRecipeScreen extends StatelessWidget{
  const SelectedRecipeScreen({super.key});


  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipesViewModel>();
    final selectedRecipe = viewModel.selectedRecipe;

    return Scaffold(
      body: Center(
        child: Text(selectedRecipe?.title ?? 'Brak wybranego przepisu'),
      )
    );

  }

}