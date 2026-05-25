import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'food/food_viewmodel.dart';
import 'recipes/recipes_viewmodel.dart';
import 'themes/main_theme.dart';

import 'root_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => FoodViewModel(),
        ),
        ChangeNotifierProxyProvider<FoodViewModel, RecipesViewModel>(
          create: (_) => RecipesViewModel(),
          update: (_, foodVm, recipiesVm) {
            recipiesVm!.updateFoodViewModel(foodVm);
            return recipiesVm;
          }
        )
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
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pl', 'PL'),
        Locale('en', 'US'),
      ],
      locale: const Locale('pl', 'PL'),
      home: const RootScreen(),
    );
  }
}