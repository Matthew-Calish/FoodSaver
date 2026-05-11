import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

class FoodItem {
  final String imageUrl;
  final String title;
  final String? description;
  final DateTime dateAdded;
  final DateTime expirationDate;

  FoodItem({
    required this.imageUrl,
    required this.title,
    this.description,
    required this.dateAdded,
    required this.expirationDate,
  });

  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiration = DateTime(expirationDate.year, expirationDate.month, expirationDate.day);

    return expiration.difference(today).inDays;
  }

  bool get isExpired {
    return daysLeft < 0;
  }

  String get formattedExpirationDate {
    final day = expirationDate.day.toString().padLeft(2, '0');
    final month = expirationDate.month.toString().padLeft(2, '0');
    return "$day.$month.${expirationDate.year}";
  }

  double get remainingLifePercentage {

    if (daysLeft <= 0) return 0.0;

    final added = DateTime(dateAdded.year, dateAdded.month, dateAdded.day);
    final expiration = DateTime(expirationDate.year, expirationDate.month, expirationDate.day);
    int totalDays = expiration.difference(added).inDays;

    totalDays = max(totalDays, 7);

    double percentage = daysLeft / totalDays;
    return percentage.clamp(0.0, 1.0);
  }

}

