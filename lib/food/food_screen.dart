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
        appBar: AppBar(
          title: const Text(
            'FoodSaver',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),

        body: _buildBody(viewModel),

        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEditFoodScreen()));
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
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.foods.length,
      itemBuilder: (BuildContext context, int index) {

        final food = viewModel.foods[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FoodItemCard(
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