import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'mainScreen/main_screen_viewmodel.dart';
import 'mainScreen/main_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => MainScreenViewModel(),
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
      home: const MainScreen(),
    );
  }
}