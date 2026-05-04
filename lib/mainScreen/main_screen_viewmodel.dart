import 'package:flutter/material.dart';

class MainScreenViewModel extends ChangeNotifier {

  int _foodInDataBaseCounter = 0;
  int get foodInDataBaseCounter => _foodInDataBaseCounter;

  void incrementCounter() {
    _foodInDataBaseCounter++;
    notifyListeners();
  }
}