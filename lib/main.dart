import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'food/food_screen_viewmodel.dart';
import 'recipes/recipes_viewmodel.dart';
import 'themes/mainTheme.dart';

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
      theme: AppTheme.mainTheme,
      home: const RootScreen(),
    );
  }
}