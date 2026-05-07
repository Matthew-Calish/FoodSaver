import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'food/food_screen_viewmodel.dart';
import 'recipes/recipes_viewmodel.dart';

import 'rootScreen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => FoodViewModel(),
        ),
        ChangeNotifierProvider(
          create: (context) => RecipesViewModel(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      title: 'FoodSaver',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const RootScreen(),
    );
  }
}