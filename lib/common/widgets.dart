import 'package:flutter/material.dart';

Widget foodSaverGradientContainer({
  required Widget child,
  double borderRadius = 0,
}
    ) {
  return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF66BB6A), // Jasny zielony
            Color(0xFF2E7D32), // Ciemny zielony
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: child
  );
}
