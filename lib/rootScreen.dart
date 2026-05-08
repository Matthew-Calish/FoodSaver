import 'package:flutter/material.dart';
import 'food/food_screen.dart';
import 'recipes/recipesScreen.dart';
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
        title: const Text(
          'FoodSaver',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: foodSaverGradientContainer(
          borderRadius: 0,
          child: Container() //bubel
        )
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _foodSaverBottomBar(),
    );
  }

  Widget _foodSaverBottomBar() {
    return foodSaverGradientContainer(
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,

        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },

        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Spiżarnia',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Przepisy',
          ),
        ],
      ),
    );
  }
}
