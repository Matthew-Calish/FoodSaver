import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:foodsaver/db_model/food_item.dart';
import 'dart:math' as math;

import 'food_viewmodel.dart';

class FoodItemCard extends StatelessWidget {

  final FoodViewModel viewModel;
  final FoodItem foodItem;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const FoodItemCard({
    super.key,
    required this.viewModel,
    required this.foodItem,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _imageAndActionButtons(),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  foodItem.name[0].toUpperCase() + foodItem.name.substring(1),
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                if (foodItem.description != null &&
                    foodItem.description!.isNotEmpty) ...[
                  Text(
                    foodItem.description!,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'TERMIN WAŻNOŚCI',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[500],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            foodItem.isExpired ? 'PO TERMINIE' : 'POZOSTAŁO',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[500],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            foodItem.formattedExpirationDate,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.0,
                              color: Colors.grey[800],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${foodItem.daysLeft.abs()} dni',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                              color: viewModel.getProgressColor(
                                foodItem.daysLeft,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          LinearProgressIndicator(
            value: foodItem.remainingLifePercentage,
            backgroundColor: Colors.grey[300],
            color: viewModel.getProgressColor(foodItem.daysLeft),
            minHeight: 10,
          ),
        ],
      ),
    );
  }

  Widget _imageAndActionButtons() {
    final state = (
      hasImage: foodItem.imagePath != null,
      hasKnownPreset: viewModel.availableFoodPresets.any(
        (c) => c.name == foodItem.name && c.assetPath != null
      ),
    );

    return Stack(
      fit: StackFit.passthrough,
      children: [
        switch (state) {
          (hasImage: true, hasKnownPreset: _) => Image.file(
            File(foodItem.imagePath!),
            height: 130,
            fit: BoxFit.cover,
          ),
          (hasImage: false, hasKnownPreset: true) => Image.asset(
            viewModel.availableFoodPresets
                .firstWhere((c) => c.name == foodItem.name && c.assetPath != null)
                .assetPath!,
            height: 130,
            fit: BoxFit.cover,
          ),
          _ => Container(
            height: 130,
            color: Colors.grey[200],
            child: const Icon(Icons.fastfood, size: 50, color: Colors.grey),
          ),
        },

        if (foodItem.isExpired) _expirationStamp(),

        _actionButtons(),
      ],
    );
  }

  Widget _actionButtons() {
    return Positioned(
      top: 10,
      right: 15,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Przycisk edycji
          Material(
            type: MaterialType.circle,
            color: Colors.white,
            elevation: 2,
            child: IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                color: Colors.blue,
                size: 20,
              ),
              onPressed: onEdit,
            ),
          ),

          const SizedBox(height: 10),

          Material(
            type: MaterialType.circle,
            color: Colors.white,
            elevation: 2,
            child: IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 20,
              ),
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    );
  }

  Widget _expirationStamp() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.4),
        child: Center(
          child: Transform.rotate(
            angle: -math.pi / 20,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                //Cień ramki
                Positioned(
                  top: 2,
                  left: 2,
                  bottom: -2,
                  right: -2,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 1.0, sigmaY: 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black87, width: 3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.redAccent, width: 3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "PO TERMINIE\nWAŻNOŚCI",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.6,
                      shadows: [
                        Shadow(
                          color: Colors.black87,
                          offset: Offset(2, 2),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
