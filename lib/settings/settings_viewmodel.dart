import 'package:flutter/material.dart';
import '../db_model/repository.dart';

class SettingsViewModel extends ChangeNotifier {
  final Repository _repository;

  SettingsViewModel(this._repository) {
    _loadSettings();
  }

  int _notificationDays = 1;
  int get notificationDays => _notificationDays;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  Future<void> _loadSettings() async {
    _isLoading = true;
    notifyListeners();

    _notificationDays = await _repository.getNotificationDays();
    
    _isLoading = false;
    notifyListeners();
  }

  void updateNotificationDays(int days) {
    _notificationDays = days;
    notifyListeners();
  }

  Future<void> saveNotificationDays(int days) async {
    await _repository.setNotificationDays(days);
    _notificationDays = days;
    notifyListeners();
  }
}
