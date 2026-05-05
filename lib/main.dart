import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'foodScreen/food_screen_viewmodel.dart';

import 'rootScreen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => FoodScreenViewModel(),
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
      ),
      home: const RootScreen(),
    );
  }
}