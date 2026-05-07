import 'package:flutter/material.dart';
import 'package:foodsaver/food_db/FoodItem.dart';

class FoodItemCard extends StatelessWidget {

  final FoodItem item;

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const FoodItemCard({
    Key? key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  Color _getProgressColor(int daysLeft) {
    if (daysLeft >= 5) {
      double t = (daysLeft - 5) / 5.0;
      return Color.lerp(Colors.yellow, Colors.green, t.clamp(0.0, 1.0)) ?? Colors.green;

    } else if (daysLeft >= 3) {
      double t = (daysLeft - 3) / 2.0;
      return Color.lerp(Colors.orange, Colors.yellow, t.clamp(0.0, 1.0)) ?? Colors.yellow;

    } else if (daysLeft > 0) {
      double t = daysLeft / 3.0;
      return Color.lerp(Colors.red, Colors.orange, t.clamp(0.0, 1.0)) ?? Colors.red;

    } else {
      return Colors.red.shade900;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),

      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          Stack(
            fit: StackFit.passthrough,
            children: [

              Image.network(
                item.imageUrl,
                height: 130,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 130,
                  color: Colors.grey[200],
                  child: const Icon(Icons.fastfood, size: 50, color: Colors.grey),
                ),
              ),

              // Przyciski akcji nałożone na zdjęcie
              Positioned(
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
                        icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                        onPressed: onEdit,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Material(
                      type: MaterialType.circle,
                      color: Colors.white,
                      elevation: 2,
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: onDelete,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),



          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [


                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  if (item.description != null && item.description!.isNotEmpty) ...[

                    Text(
                      item.description!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],


                  const SizedBox(height: 8),


                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Wiersz 1: Etykiety (Nagłówki)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'TERMIN WAŻNOŚCI',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[500],
                            ),
                          ),
                          Text(
                            'POZOSTAŁO',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2), // Opcjonalny odstęp między nagłówkiem a wartością
                      // Wiersz 2: Wartości
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start, // Wyrównuje wartości do dolnej linii
                        children: [
                          Text(
                            item.formattedExpirationDate,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.0,
                              color: Colors.grey[800],
                            ),
                          ),
                          Text(
                            '${item.daysLeft} dni',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                              color: _getProgressColor(item.daysLeft),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),



          LinearProgressIndicator(
            value: item.remainingLifePercentage,
            backgroundColor: Colors.grey[300],
            color: _getProgressColor(item.daysLeft),
            minHeight: 10,
          ),
        ],
      ),
    );
  }
}