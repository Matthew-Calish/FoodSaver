import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:foodsaver/database/food_fields.dart';

class FoodItem {
  final int? id;
  final String? description;
  final String name;
  final String? imagePath;
  final DateTime dateAdded;
  final DateTime expirationDate;

  FoodItem({
    this.id,
    this.description,
    required this.name,
    this.imagePath,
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


  FoodItem.fromMap(Map<String, dynamic> result)
      : id = result[FoodFields.id],
        description = result[FoodFields.description],
        name = result[FoodFields.name],
        imagePath = result[FoodFields.imagePath],
        dateAdded = DateTime.parse(result[FoodFields.dateAdded] as String),
        expirationDate = DateTime.parse(result[FoodFields.dateExpiration] as String);

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      FoodFields.description: description,
      FoodFields.name: name,
      FoodFields.imagePath: imagePath,
      FoodFields.dateAdded: dateAdded.toIso8601String(),
      FoodFields.dateExpiration: expirationDate.toIso8601String()
    };

    if (id != null) {
      map[FoodFields.id] = id;
    }

    return map;
  }

}

