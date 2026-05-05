import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../database/model_food.dart';
import 'main_screen_viewmodel.dart';
import 'foodItemCard.dart';
import 'package:foodsaver/food/FoodItem.dart';


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late DataBase handler;
  late Future<List<Food>> _foodFuture;


  Future<void> addFood() async {
    final existingFood = await handler.retrieveFood();
    final existingIds = existingFood.map((e) => e.id).toList();

    final seedFood = <Food>[
      Food(
        id: 1,
        name: "Mleko 3.2%",
        description: "Trzymać w lodówce. Otworzone wczoraj.",
        img: "https://koziafarma.pl/wp-content/uploads/2023/09/2.png",
        dateAdded: DateTime.now(),
        dateExpiration: DateTime.now().add(const Duration(days: 6))),
      Food(
          id: 2,
          name: "Chleb",
          description: "Dobry chleb",
          img: "https://img.wprost.pl/img/ten-domowy-chleb-pieke-w-niedziele-niehandlowa-szybki-przepis-zawsze-sie-udaje/4a/43/864e59795a2b7d112f33572cac6d.webp",
          dateAdded: DateTime.now().subtract(const Duration(days: 10)),
          dateExpiration: DateTime.now().add(const Duration(days: 10))),
      Food(
          id: 3,
          name: "Jajka M",
          description: "Z piątnicy, nobo skąd?",
          img: "https://i.iplsc.com/czy-kolor-skorupki-jajka-ma-znaczenie-ktore-jajka-sa-lepsze-/000M5PZ59XVKAQTV-C123-F4.jpg",
          dateAdded: DateTime.now().subtract(const Duration(days: 8)),
          dateExpiration: DateTime.now().add(const Duration(days: 0))),
      Food(
          id: 4,
          name: "Masło",
          description: "mmmmmasełko",
          img: "https://cdn.galleries.smcloud.net/t/galleries/gf-g2YK-HB8Z-5Ceq_czy-maslo-jest-zdrowe-wszystko-o-masle-1920x1080-nocrop.jpg",
          dateAdded: DateTime.now().subtract(const Duration(days: 8)),
          dateExpiration: DateTime.now().add(const Duration(days: 1)))
    ];

    final missingStudents = seedFood
        .where((e) => !existingIds.contains(e.id))
        .toList();

    if (missingStudents.isNotEmpty) {
      await handler.insertFood(missingStudents);
    }
  }

  Future<List<Food>> _loadFood() async {
    await handler.initializeDB();
    await addFood();
    return handler.retrieveFood();
  }

  @override
  void initState() {
    super.initState();
    handler = DataBase();
    _foodFuture = _loadFood();
  }

  @override
  void dispose() {
    unawaited(handler.closeDB());
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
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
        body: FutureBuilder<List<Food>>(
          future: _foodFuture,
          builder: (BuildContext context, AsyncSnapshot<List<Food>> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.green));
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Wystąpił błąd: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'Twoja spiżarnia jest pusta.\nDodaj coś!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              );
            }

            final foods = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: foods.length,
              itemBuilder: (BuildContext context, int index) {
                final food = foods[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FoodItemCard(
                    item: FoodItem(
                      imageUrl: food.img,
                      title: food.name,
                      description: food.description,
                      dateAdded: food.dateAdded,
                      expirationDate: food.dateExpiration,
                    ),
                    onEdit: () async {
                    },
                    onDelete: () async {
                      // if (food.id != null) {
                      //   await DataBase().deleteFood(food.id!);
                      //   _refreshFoods(); // Odświeża FutureBuilder
                      // }
                    },
                  ),
                );
              },
            );
          },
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
