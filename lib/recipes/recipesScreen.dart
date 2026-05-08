import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'recipes_viewmodel.dart';


class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<RecipesViewModel>();

    return Scaffold(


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