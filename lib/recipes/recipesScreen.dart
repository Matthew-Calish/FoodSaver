import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'recipes_viewmodel.dart';


class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<RecipesViewModel>();

    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'FoodSaver',
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white),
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
    );
  }

  Widget _buildBody(RecipesViewModel viewModel){

    return const Center(
      child: Text(
        'Na ten moment brak przepisów.\nPrzepraszamy.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18, color: Colors.grey),
      ),
    );

  }
}