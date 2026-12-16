import 'package:flutter/material.dart';
import 'common/navigation.dart';
import 'food/main/food_screen.dart';
import 'recipes/recipes_screen.dart';
import 'settings/settings_screen.dart';
import 'common/widgets.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [FoodScreen(), RecipesScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'FoodSaver',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => slideScreenNavigation(context, const SettingsScreen(), () {}),
          ),
        ],
        backgroundColor: Colors.transparent,
        flexibleSpace: foodSaverGradientContainer(
          borderRadius: 0,
          child: Container() //bubel
        )
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: FadeIndexedStack(
            index: _currentIndex,
            children: _screens,
          )
      ),
      bottomNavigationBar: _foodSaverBottomBar(),
    );
  }

  Widget _foodSaverBottomBar() {
    return foodSaverGradientContainer(
      child: BottomNavigationBar(

        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },

        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Icon(Icons.home_outlined),
            ),
            activeIcon: Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Icon(Icons.home),
            ),
            label: 'Spiżarnia',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Icon(Icons.menu_book_outlined),
            ),
            activeIcon: Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Icon(Icons.menu_book),
            ),
            label: 'Przepisy',
          ),
        ],
      ),
    );
  }
}
