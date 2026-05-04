import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main_screen_viewmodel.dart';
import 'foodItemCard.dart';
import 'package:foodsaver/food/FoodItem.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<MainScreenViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FoodSaver',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF66BB6A),
                Color(0xFF2E7D32),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            spacing: 10,
            children: [
              FoodItemCard(
                item: FoodItem(
                  imageUrl: 'https://koziafarma.pl/wp-content/uploads/2023/09/2.png',
                  title: 'Mleko 3.2%',
                  description: 'Trzymać w lodówce. Otworzone wczoraj.',
                  dateAdded: DateTime.now(),
                  expirationDate: DateTime.now().add(const Duration(days: 6)),
                ),
                onEdit: () {},
                onDelete: () {},
              ),
              FoodItemCard(
                item: FoodItem(
                  imageUrl: 'https://img.wprost.pl/img/ten-domowy-chleb-pieke-w-niedziele-niehandlowa-szybki-przepis-zawsze-sie-udaje/4a/43/864e59795a2b7d112f33572cac6d.webp',
                  title: 'Chleb',
                  description: 'Dobry chleb.',
                  dateAdded: DateTime.now().subtract(const Duration(days: 10)),
                  expirationDate: DateTime.now().add(const Duration(days: 10)),
                ),
                onEdit: () {},
                onDelete: () {},
              ),
              FoodItemCard(
                item: FoodItem(
                  imageUrl: 'https://i.iplsc.com/czy-kolor-skorupki-jajka-ma-znaczenie-ktore-jajka-sa-lepsze-/000M5PZ59XVKAQTV-C123-F4.jpg',
                  title: 'Jajka M',
                  description: 'Z piątnicy, nobo skąd?',
                  dateAdded: DateTime.now().subtract(const Duration(days: 8)),
                  expirationDate: DateTime.now().add(const Duration(days: 0)),
                ),
                onEdit: () {},
                onDelete: () {},
              ),
              const SizedBox(height: 60),

            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF66BB6A), // Jasny zielony
              Color(0xFF2E7D32), // Ciemny zielony
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,

          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white70,

          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Spiżarnia',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Przepisy',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.green,
        child: const Icon(
            Icons.add,
          color: Colors.white,
        ),
      )
    );
  }
}