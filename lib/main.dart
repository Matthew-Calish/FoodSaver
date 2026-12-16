import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'database/database.dart';
import 'database/repository.dart';
import 'food/add&edit/food_adding_session_viewmodel.dart';
import 'food/main/food_viewmodel.dart';
import 'recipes/recipes_viewmodel.dart';
import 'settings/settings_viewmodel.dart';
import 'common/notification_service.dart';
import 'themes/main_theme.dart';
import 'database/firebase/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'root_screen.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService().init();

  final dataBase = DataBase();
  await dataBase.initializeDB();

  final repository = Repository(dataBase);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => FoodViewModel(repository),
        ),
        ChangeNotifierProvider(
          create: (_) => RecipesViewModel(repository),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(repository),
        ),
        ChangeNotifierProvider(
            create: (_) => FoodAddingSessionViewModel()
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