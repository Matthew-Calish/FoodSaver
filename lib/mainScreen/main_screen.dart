import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main_screen_viewmodel.dart';

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<MainScreenViewModel>();

    return Scaffold(
      appBar: AppBar(
          title: const Text('FoodSaver'),
        backgroundColor: Colors.greenAccent,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Nacisnąłeś przycisk tyle razy:'),
            Text(
              '${viewModel.counter}',
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<MainScreenViewModel>().incrementCounter(),
        child: const Icon(Icons.add),
      ),
    );
  }
}