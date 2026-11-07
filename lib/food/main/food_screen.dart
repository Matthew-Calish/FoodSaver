import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../common/widgets.dart';
import 'food_viewmodel.dart';
import 'food_item_card.dart';
import 'package:foodsaver/database/food_item.dart';
import '../add&edit/add&edit_food_screen.dart';

class FoodScreen extends StatelessWidget {
  const FoodScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<FoodViewModel>();

    return Scaffold(
        body: _buildBody(viewModel),
        floatingActionButton: _mainFloatingButton(context, viewModel)
    );
  }

  Widget _buildBody(FoodViewModel viewModel) {
    return Column(
      children: [
        _buildTopMenu(viewModel),

        Expanded(
          child: _buildContent(viewModel),
        ),
      ],
    );
  }


  Widget _buildContent(FoodViewModel viewModel) {

    final state = (
    isLoading: viewModel.isLoading,
    hasError: viewModel.errorMessage != null,
    isEmpty: viewModel.foods.isEmpty
    );

    return switch (state) {

      (isLoading: true, hasError: _, isEmpty: _) =>
      const Center(child: CircularProgressIndicator(color: Colors.green)),


      (isLoading: false, hasError: true, isEmpty: _) =>
          Center(
            child: Text(
              'Wystąpił błąd: ${viewModel.errorMessage}',
              style: const TextStyle(color: Colors.red),
            ),
          ),

      (isLoading: false, hasError: false, isEmpty: true) =>
      const Center(
        child: Text(
          'Twoja spiżarnia jest pusta.\nDodaj coś!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),

      _ => ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 80),
        itemCount: viewModel.foods.length,
        itemBuilder: (BuildContext context, int index) {

          final foodItem = viewModel.foods[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FoodItemCard(
              viewModel: viewModel,
              foodItem: foodItem,
              onEdit: () {
                viewModel.currentFood = foodItem;
                viewModel.goToAddEditFoodScreen(context);
              },
              onDelete: () {
                viewModel.deleteFood(foodItem.id!);
              },
            ),
          );
        },
      ),
    };
  }

  Widget _buildTopMenu(FoodViewModel viewModel) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 5),
            child: const Text(
              'Moja spiżarnia',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700
              ),
            ),
          ),
          Row(
            children: [

              PopupMenuButton<String>(
                icon: const Icon(Icons.filter_list),
                tooltip: 'Filtruj',
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (value) {
                  viewModel.setFilterOption(value);
                  debugPrint('Wybrano filtr: $value');
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'all', child: Text('Wszystko')),
                  const PopupMenuItem(value: 'fresh', child: Text('Przed terminem')),
                  const PopupMenuItem(value: 'expired', child: Text('Po terminie')),
                ],
              ),

              const SizedBox(width: 8),

              PopupMenuButton<String>(
                icon: const Icon(Icons.sort, color: Colors.green),
                tooltip: 'Sortuj',
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (value) {
                  viewModel.setSortOption(value);
                  debugPrint('Wybrano sortowanie: $value');
                },
                itemBuilder: (context) => [
                  buildSortMenuItem('date_asc', 'Kolejność dodania', Icons.arrow_upward),
                  buildSortMenuItem('date_desc', 'Kolejność dodania', Icons.arrow_downward),
                  const PopupMenuDivider(),
                  buildSortMenuItem('exp_asc', 'Czas do przeterminowania', Icons.arrow_upward),
                  buildSortMenuItem('exp_desc', 'Czas do przeterminowania', Icons.arrow_downward),
                  const PopupMenuDivider(),
                  buildSortMenuItem('alpha_asc', 'Alfabetycznie (A-Z)', Icons.sort_by_alpha),
                  buildSortMenuItem('alpha_desc', 'Alfabetycznie (Z-A)', Icons.sort_by_alpha),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }



  Widget _mainFloatingButton(BuildContext context, FoodViewModel viewModel){
    return FloatingActionButton(
      onPressed: () => viewModel.goToAddEditFoodScreen(context),
      backgroundColor: Colors.green,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

}