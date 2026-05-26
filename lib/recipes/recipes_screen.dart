import 'package:flutter/material.dart';
import 'package:foodsaver/recipes/recipe_card.dart';
import 'package:provider/provider.dart';
import '../common/widgets.dart';
import '../food/food_viewmodel.dart';
import 'package:foodsaver/recipes/filter_options.dart';
import 'package:foodsaver/recipes/recipes_viewmodel.dart';



class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipesViewModel>();

    return Scaffold(body: _buildBody(viewModel));
  }

  Widget _buildBody(RecipesViewModel viewModel) {
    return Column(
      children: [
        _buildTopMenu(viewModel),

        Expanded(child: _buildContent(viewModel)),
      ],
    );
  }

  Widget _buildContent(RecipesViewModel viewModel) {
    final state = (
      isLoading: viewModel.isLoading,
      hasError: viewModel.errorMessage != null,
      isEmpty: viewModel.recipes.isEmpty,
    );

    return switch (state) {
      (isLoading: true, hasError: _, isEmpty: _) => const Center(
        child: CircularProgressIndicator(color: Colors.green),
      ),

      (isLoading: false, hasError: true, isEmpty: _) => Center(
        child: Text(
          'Wystąpił błąd: ${viewModel.errorMessage}',
          style: const TextStyle(color: Colors.red),
        ),
      ),

      (isLoading: false, hasError: false, isEmpty: true) => const Center(
        child: Text(
          'Na ten moment brak przepisów.\nPrzepraszamy',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),

      _ => ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 80),
        itemCount: viewModel.recipes.length,
        itemBuilder: (BuildContext context, int index) {
          final recipe = viewModel.recipes.toList()[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: RecipeCard(viewModel: viewModel, recipe: recipe),
          );
        },
      ),
    };
  }

  Widget _buildTopMenu(RecipesViewModel viewModel) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 5),
                child: const Text(
                  'Przepisy',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700
                  ),
                ),
              ),
              Row(
                children: [
                  _filterButton(FilterOption.wszystko, viewModel),
                  const SizedBox(width: 8),
                  _filterButton(FilterOption.dopasowane, viewModel),
                  
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort, color: Colors.green),
                    tooltip: 'Sortuj',
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      debugPrint('Wybrano sortowanie: $value');
                    },
                    itemBuilder: (context) => [
                      buildSortMenuItem(
                        'date_asc',
                        'Kolejność dodania',
                        Icons.arrow_upward,
                      ),
                      buildSortMenuItem(
                        'date_desc',
                        'Kolejność dodania',
                        Icons.arrow_downward,
                      ),
                      const PopupMenuDivider(),
                      buildSortMenuItem(
                        'exp_asc',
                        'Czas do przeterminowania',
                        Icons.arrow_upward,
                      ),
                      buildSortMenuItem(
                        'exp_desc',
                        'Czas do przeterminowania',
                        Icons.arrow_downward,
                      ),
                      const PopupMenuDivider(),
                      buildSortMenuItem(
                        'alpha_asc',
                        'Alfabetycznie (A-Z)',
                        Icons.sort_by_alpha,
                      ),
                      buildSortMenuItem(
                        'alpha_desc',
                        'Alfabetycznie (Z-A)',
                        Icons.sort_by_alpha,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 5),
          _searchRecipes(viewModel)
          
        ],
      ),
    );
  }

  Widget _filterButton(FilterOption option, RecipesViewModel viewModel) {
    final bool isSelected = viewModel.selectedFilterOption == option;

    return GestureDetector(
      onTap: () {
        viewModel.selectedFilterOption = option;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        decoration: BoxDecoration(

          gradient: isSelected ? const LinearGradient(
            colors: [
              Color(0xFF66BB6A),
              Color(0xFF2E7D32),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ): LinearGradient(
            colors: [
              Colors.transparent.withOpacity(0.01),
              Colors.transparent.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          // color: isSelected ? null : Colors.grey,
          borderRadius: BorderRadius.circular(30.0),
        ),
        child: Text(
          option.name.toString()[0].toUpperCase() +
              option.name.toString().substring(1),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 14.0,
          ),
        ),
      ),
    );
  }

  Widget _searchRecipes( RecipesViewModel viewModel){
    
    return TextFormField(
      controller: viewModel.recipeSearchController,
      decoration: InputDecoration(
        labelText: 'Wyszukaj przepis',
        prefixIcon: const Icon(Icons.search),
      ),
      onChanged: (value) {
        //viewModel.searchRecipes(value);
      },
      onEditingComplete: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
    
  }
}
