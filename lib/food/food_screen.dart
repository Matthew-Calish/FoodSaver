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

        floatingActionButton: FloatingActionButton(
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
        )
    );
  }


  Widget _buildBody(FoodViewModel viewModel) {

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
}