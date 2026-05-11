import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'food_screen_viewmodel.dart';
import 'foodItemCard.dart';
import 'package:foodsaver/food_db/FoodItem.dart';
import 'add&edit_food_screen.dart';

class FoodScreen extends StatelessWidget {
  const FoodScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<FoodViewModel>();

    return Scaffold(
        body: _buildBody(viewModel),
        floatingActionButton: _mainFloatingButton(context)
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
          final food = viewModel.foods[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FoodItemCard(
              viewModel: viewModel,
              item: FoodItem(
                imageUrl: food.img,
                title: food.name,
                description: food.description,
                dateAdded: food.dateAdded,
                expirationDate: food.dateExpiration,
              ),
              onEdit: () async {
                // Logika edycji
              },
              onDelete: () {
                viewModel.deleteFood(food.id);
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
          const Text(
            'Moja spiżarnia',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            children: [

              PopupMenuButton<String>(
                icon: const Icon(Icons.filter_list),
                tooltip: 'Filtruj',
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (value) {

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

                  debugPrint('Wybrano sortowanie: $value');
                },
                itemBuilder: (context) => [
                  _buildSortMenuItem('date_asc', 'Kolejność dodania', Icons.arrow_upward),
                  _buildSortMenuItem('date_desc', 'Kolejność dodania', Icons.arrow_downward),
                  const PopupMenuDivider(),
                  _buildSortMenuItem('exp_asc', 'Czas do przeterminowania', Icons.arrow_upward),
                  _buildSortMenuItem('exp_desc', 'Czas do przeterminowania', Icons.arrow_downward),
                  const PopupMenuDivider(),
                  _buildSortMenuItem('alpha_asc', 'Alfabetycznie (A-Z)', Icons.sort_by_alpha),
                  _buildSortMenuItem('alpha_desc', 'Alfabetycznie (Z-A)', Icons.sort_by_alpha),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

// Pomocnicza metoda dla estetycznych elementów menu sortowania
  PopupMenuItem<String> _buildSortMenuItem(String value, String text, IconData icon) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[700]),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }


  Widget _buildBody2(FoodViewModel viewModel) {

    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.green));
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Text(
          'Wystąpił błąd: ${viewModel.errorMessage}',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (viewModel.foods.isEmpty) {
      return const Center(
        child: Text(
          'Twoja spiżarnia jest pusta.\nDodaj coś!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 80),
      itemCount: viewModel.foods.length,
      itemBuilder: (BuildContext context, int index) {

        final food = viewModel.foods[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FoodItemCard(
            viewModel: viewModel,
            item: FoodItem(
              imageUrl: food.img,
              title: food.name,
              description: food.description,
              dateAdded: food.dateAdded,
              expirationDate: food.dateExpiration,
            ),
            onEdit: () async {
              // Logika edycji
            },
            onDelete: () {
              viewModel.deleteFood(food.id);
            },
          ),
        );
      },
    );
    
    
  }

  Widget _mainFloatingButton(BuildContext context){
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
            context,
            PageRouteBuilder(

              pageBuilder: (context, animation, secondaryAnimation) {
                return const AddEditFoodScreen();
              },

              transitionDuration: const Duration(milliseconds: 300),

              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                const begin = Offset(1.0, 0.0);
                const end = Offset.zero;

                var curvedAnimation = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                );

                var slideTween = Tween(begin: begin, end: end);

                return FadeTransition(
                  opacity: curvedAnimation,
                  child: SlideTransition(
                    position: slideTween.animate(curvedAnimation),
                    child: child,
                  ),
                );
              },
            )
        );
      },
      backgroundColor: Colors.green,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }
}